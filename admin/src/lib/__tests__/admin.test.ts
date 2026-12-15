import { describe, expect, it } from "vitest";
import { formatInr, isPrivilegedRole } from "../supabase";

describe("admin helpers", () => {
  it("recognizes privileged admin & moderator roles only", () => {
    expect(isPrivilegedRole("admin")).toBe(true);
    expect(isPrivilegedRole("moderator")).toBe(true);
    expect(isPrivilegedRole("customer")).toBe(false);
    expect(isPrivilegedRole(null)).toBe(false);
  });

  it("formats INR revenue metrics", () => {
    expect(formatInr(234990)).toContain("2,34,990");
  });
});
