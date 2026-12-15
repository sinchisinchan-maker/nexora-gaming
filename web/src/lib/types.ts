export interface Category {
  id: string;
  name: string;
  slug: string;
  description?: string | null;
  image_url?: string | null;
}

export interface Brand {
  id: string;
  name: string;
  logo_url?: string | null;
  description?: string | null;
}

export interface ProductVariant {
  id: string;
  variant_name: string;
  variant_value: string;
  additional_price: number;
  stock_quantity: number;
}

export interface ProductSpec {
  specification_name: string;
  specification_value: string;
}

export interface Product {
  id: string;
  category_id: string;
  brand_id: string;
  name: string;
  slug: string;
  description: string;
  price: number;
  original_price?: number | null;
  sku: string;
  stock_quantity: number;
  rating: number;
  warranty: string;
  is_featured: boolean;
  category?: { name: string; slug: string } | null;
  brand?: { name: string } | null;
  images?: { image_url: string; display_order: number }[];
  variants?: ProductVariant[];
  specifications?: ProductSpec[];
}

export interface CartItem {
  id: string;
  product: Product;
  variant?: ProductVariant | null;
  quantity: number;
}
