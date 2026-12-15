export function formatInr(amount: number): string {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  }).format(amount);
}

export function discountPercent(price: number, originalPrice?: number | null): number {
  if (!originalPrice || originalPrice <= price || originalPrice <= 0) return 0;
  return Math.round(((originalPrice - price) / originalPrice) * 100);
}

export interface ParsedSearchQuery {
  keywords: string;
  maxPrice?: number;
  minPrice?: number;
  categoryHint?: string;
}

export function parseNaturalSearch(rawQuery: string): ParsedSearchQuery {
  let cleaned = rawQuery.trim();
  let maxPrice: number | undefined;
  let minPrice: number | undefined;

  const underMatch = cleaned.match(/(?:under|below|less\s+than|<)\s*[₹rs.\s]*([\d,]+)/i);
  if (underMatch) {
    maxPrice = Number(underMatch[1].replace(/,/g, ""));
    cleaned = cleaned.replace(underMatch[0], "");
  }

  const aboveMatch = cleaned.match(/(?:above|over|more\s+than|>)\s*[₹rs.\s]*([\d,]+)/i);
  if (aboveMatch) {
    minPrice = Number(aboveMatch[1].replace(/,/g, ""));
    cleaned = cleaned.replace(aboveMatch[0], "");
  }

  const categoryMap: Record<string, string> = {
    mouse: "gaming-mice",
    mice: "gaming-mice",
    keyboard: "gaming-keyboards",
    laptop: "gaming-laptops",
    desktop: "gaming-desktops",
    monitor: "gaming-monitors",
    headset: "gaming-headsets",
    controller: "gaming-controllers",
    chair: "gaming-chairs",
    desk: "gaming-accessories",
  };

  let categoryHint: string | undefined;
  const lower = cleaned.toLowerCase();
  for (const [key, slug] of Object.entries(categoryMap)) {
    if (lower.includes(key)) {
      categoryHint = slug;
      break;
    }
  }

  const keywords = cleaned.replace(/\bgaming\b/gi, "").replace(/\s+/g, " ").trim();
  return { keywords, maxPrice, minPrice, categoryHint };
}
