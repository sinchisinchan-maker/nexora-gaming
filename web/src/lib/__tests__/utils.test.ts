import { describe, expect, it } from "vitest";
import { discountPercent, formatInr, parseNaturalSearch } from "../utils";

describe("web utils", () => {
  it("formats INR cleanly", () => {
    expect(formatInr(50000)).toContain("50,000");
  });

  it("computes discount percentage", () => {
    expect(discountPercent(1499, 2499)).toBe(40);
    expect(discountPercent(2000, 1500)).toBe(0);
  });

  it("parses natural language gaming search queries", () => {
    const parsed = parseNaturalSearch("Gaming mouse under ₹2000");
    expect(parsed.maxPrice).toBe(2000);
    expect(parsed.categoryHint).toBe("gaming-mice");
  });
});
