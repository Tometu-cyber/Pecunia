-- Suppression définitive d'un compte bancaire et de tout ce qui lui est lié.
-- Script idempotent : peut être relancé sans risque.
--
-- Une fonction pour que tout se fasse en une seule transaction. « security invoker » :
-- les politiques RLS s'appliquent, un utilisateur ne peut agir que sur ses propres lignes.
create or replace function public.delete_bank_account(p_account_id uuid)
returns void
language plpgsql
security invoker
set search_path = public
as $$
begin
  if not exists (select 1 from public.accounts where id = p_account_id) then
    raise exception 'account not found' using errcode = 'P0002';
  end if;

  -- Virements : la ligne restée sur l'autre compte devient une régularisation. Son solde
  -- ne change pas et elle ne compte ni en dépense ni en revenu.
  update public.transactions t
  set type = 'adjust',
      transfer_id = null,
      counterpart_account_id = null,
      place = 'Virement · ' || (select name from public.accounts where id = p_account_id) || ' (supprimé)'
  where t.account_id <> p_account_id
    and t.transfer_id in (select transfer_id from public.transactions where account_id = p_account_id and transfer_id is not null);

  -- Références sans clé étrangère
  delete from public.forecast_decisions d
  using public.recurrences r
  where (r.account_id = p_account_id or r.to_account_id = p_account_id)
    and d.source_key like 'rec:' || r.id || ':%';

  update public.categories
  set restricted_account_ids = array_remove(restricted_account_ids, p_account_id)
  where p_account_id = any (restricted_account_ids);

  -- Le reste suit par « on delete cascade » : transactions, récurrences, lignes prévues, objectifs.
  delete from public.accounts where id = p_account_id;
end;
$$;

revoke all on function public.delete_bank_account(uuid) from public, anon;
grant execute on function public.delete_bank_account(uuid) to authenticated;
