import type { Account } from "./types";

/** Nom court d'un compte pour les puces (« Compte courant » → « Courant »). */
export function shortAccountName(account: Account): string {
  const stripped = account.name.replace(/^(compte|épargne)\s+/i, "").trim();
  if (!stripped) return account.name;
  return stripped.charAt(0).toUpperCase() + stripped.slice(1);
}

/** Confirmation de suppression : le nom tapé correspond (casse et espaces autour ignorés). */
export function matchesAccountName(typed: string, name: string): boolean {
  const clean = (s: string) => s.normalize("NFC").trim().toLocaleLowerCase("fr-FR");
  return clean(typed) === clean(name);
}
