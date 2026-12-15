import { supabase, isSupabaseConfigured } from "./supabase";
import type { Category, Product } from "./types";

const PRODUCT_SELECT = `
  id, category_id, brand_id, name, slug, description, price, original_price,
  sku, stock_quantity, rating, warranty, is_featured,
  category:categories(name, slug),
  brand:brands(name),
  images:product_images(image_url, display_order),
  variants:product_variants(id, variant_name, variant_value, additional_price, stock_quantity),
  specifications:product_specifications(specification_name, specification_value)
`;

export async function getCategories(): Promise<Category[]> {
  if (!isSupabaseConfigured) return [];
  const { data } = await supabase
    .from("categories")
    .select("id, name, slug, description, image_url")
    .eq("is_active", true)
    .order("name");
  return (data as Category[] | null) ?? [];
}

export async function getProducts(filters?: {
  categorySlug?: string;
  brand?: string;
  query?: string;
  minPrice?: number;
  maxPrice?: number;
  minRating?: number;
  inStockOnly?: boolean;
  sortBy?: string;
}): Promise<Product[]> {
  if (!isSupabaseConfigured) return [];

  let q = supabase.from("products").select(PRODUCT_SELECT).eq("is_active", true);
  if (filters?.inStockOnly) q = q.gt("stock_quantity", 0);
  if (filters?.minPrice !== undefined) q = q.gte("price", filters.minPrice);
  if (filters?.maxPrice !== undefined) q = q.lte("price", filters.maxPrice);
  if (filters?.minRating !== undefined) q = q.gte("rating", filters.minRating);
  if (filters?.query?.trim()) {
    const term = filters.query.trim();
    q = q.or(`name.ilike.%${term}%,description.ilike.%${term}%`);
  }

  const { data } = await q;
  let list = ((data as unknown as Product[]) ?? []);

  if (filters?.categorySlug) {
    list = list.filter((p) => p.category?.slug === filters.categorySlug);
  }
  if (filters?.brand) {
    list = list.filter((p) => p.brand?.name === filters.brand);
  }

  switch (filters?.sortBy) {
    case "price_asc":
      list.sort((a, b) => Number(a.price) - Number(b.price));
      break;
    case "price_desc":
      list.sort((a, b) => Number(b.price) - Number(a.price));
      break;
    case "rating":
      list.sort((a, b) => Number(b.rating) - Number(a.rating));
      break;
    default:
      list.sort((a, b) => Number(b.is_featured) - Number(a.is_featured));
  }
  return list;
}

export async function getProductById(id: string): Promise<Product | null> {
  if (!isSupabaseConfigured) return null;
  const { data } = await supabase.from("products").select(PRODUCT_SELECT).eq("id", id).maybeSingle();
  return (data as unknown as Product | null) ?? null;
}
