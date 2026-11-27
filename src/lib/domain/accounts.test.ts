import { describe, expect, it } from "vitest";
import { matchesAccountName } from "./accounts";

describe("matchesAccountName", () => {
  it("ignore la casse et les espaces autour", () => {
    expect(matchesAccountName("  titres-resto ", "Titres-Resto")).toBe(true);
  });
  it("refuse un nom vide, partiel ou différent", () => {
    expect(matchesAccountName("", "Livret A")).toBe(false);
    expect(matchesAccountName("Livret", "Livret A")).toBe(false);
    expect(matchesAccountName("LivretA", "Livret A")).toBe(false);
  });
});
