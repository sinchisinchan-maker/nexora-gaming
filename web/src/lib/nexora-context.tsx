"use client";

import React, { createContext, useCallback, useContext, useEffect, useState } from "react";
import type { User } from "@supabase/supabase-js";
import { supabase } from "./supabase";
import type { CartItem, Product, ProductVariant } from "./types";

interface NexoraContextValue {
  user: User | null;
  cart: CartItem[];
  wishlist: Product[];
  compareList: Product[];
  couponCode: string | null;
  discount: number;
  addToCart: (product: Product, variant?: ProductVariant | null, quantity?: number) => Promise<string | null>;
  updateCartQty: (itemId: string, quantity: number) => Promise<void>;
  removeFromCart: (itemId: string) => Promise<void>;
  applyCoupon: (code: string) => Promise<string | null>;
  clearCartLocal: () => void;
  toggleWishlist: (product: Product) => Promise<void>;
  addToCompare: (product: Product) => string | null;
  removeFromCompare: (productId: string) => void;
  refreshSyncedState: () => Promise<void>;
}

const NexoraContext = createContext<NexoraContextValue | undefined>(undefined);

export function NexoraProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [cart, setCart] = useState<CartItem[]>([]);
  const [wishlist, setWishlist] = useState<Product[]>([]);
  const [compareList, setCompareList] = useState<Product[]>([]);
  const [couponCode, setCouponCode] = useState<string | null>(null);
  const [discount, setDiscount] = useState(0);

  const loadSyncedCartAndWishlist = useCallback(async (uid: string | null) => {
    if (!uid) {
      const localCart = typeof window !== "undefined" ? localStorage.getItem("nexora_guest_cart") : null;
      if (localCart) {
        try {
          setCart(JSON.parse(localCart));
        } catch {
          setCart([]);
        }
      }
      return;
    }

    try {
      const { data: cartRow } = await supabase.from("carts").select("id").eq("user_id", uid).maybeSingle();
      if (cartRow?.id) {
        const { data: items } = await supabase
          .from("cart_items")
          .select(`
            id, quantity, variant_id,
            product:products(*, category:categories(name, slug), brand:brands(name), images:product_images(image_url, display_order), variants:product_variants(*))
          `)
          .eq("cart_id", cartRow.id);

        if (items) {
          const mapped: CartItem[] = items
            .filter((row: Record<string, unknown>) => Boolean(row.product))
            .map((row: Record<string, unknown>) => {
              const prod = row.product as Product;
              const variant = prod.variants?.find((v) => v.id === row.variant_id) ?? null;
              return {
                id: String(row.id),
                product: prod,
                variant,
                quantity: Number(row.quantity),
              };
            });
          setCart(mapped);
        }
      }

      const { data: wlRow } = await supabase.from("wishlists").select("id").eq("user_id", uid).maybeSingle();
      if (wlRow?.id) {
        const { data: wlItems } = await supabase
          .from("wishlist_items")
          .select("product:products(*, category:categories(name, slug), brand:brands(name), images:product_images(image_url, display_order))")
          .eq("wishlist_id", wlRow.id);
        if (wlItems) {
          setWishlist(
            wlItems
              .map((r: Record<string, unknown>) => r.product as Product)
              .filter(Boolean),
          );
        }
      }
    } catch {
      // Keep local state if backend is not yet configured
    }
  }, []);

  useEffect(() => {
    supabase.auth.getUser().then(({ data }) => {
      setUser(data.user ?? null);
      loadSyncedCartAndWishlist(data.user?.id ?? null);
    });

    const { data: sub } = supabase.auth.onAuthStateChange((_event, session) => {
      const nextUser = session?.user ?? null;
      setUser(nextUser);
      loadSyncedCartAndWishlist(nextUser?.id ?? null);
    });

    return () => sub.subscription.unsubscribe();
  }, [loadSyncedCartAndWishlist]);

  const persistGuestCart = (next: CartItem[]) => {
    setCart(next);
    if (typeof window !== "undefined") {
      localStorage.setItem("nexora_guest_cart", JSON.stringify(next));
    }
  };

  const addToCart = async (product: Product, variant?: ProductVariant | null, quantity = 1) => {
    const maxStock = variant?.stock_quantity ?? product.stock_quantity;
    if (maxStock <= 0) return "Out of stock";

    if (!user) {
      const existing = cart.find((i) => i.product.id === product.id && i.variant?.id === variant?.id);
      const nextQty = (existing?.quantity ?? 0) + quantity;
      if (nextQty > maxStock) return `Only ${maxStock} units available`;
      const next = existing
        ? cart.map((i) => (i.id === existing.id ? { ...i, quantity: nextQty } : i))
        : [...cart, { id: `${product.id}-${variant?.id ?? "base"}`, product, variant, quantity }];
      persistGuestCart(next);
      return null;
    }

    const { data: cartRow } = await supabase.from("carts").select("id").eq("user_id", user.id).single();
    if (!cartRow) return "Cart unavailable";

    const existing = cart.find((i) => i.product.id === product.id && i.variant?.id === variant?.id);
    const nextQty = (existing?.quantity ?? 0) + quantity;
    if (nextQty > maxStock) return `Only ${maxStock} units available`;

    if (existing) {
      await supabase.from("cart_items").update({ quantity: nextQty }).eq("id", existing.id);
    } else {
      await supabase.from("cart_items").insert({
        cart_id: cartRow.id,
        product_id: product.id,
        variant_id: variant?.id ?? null,
        quantity,
      });
    }
    await loadSyncedCartAndWishlist(user.id);
    return null;
  };

  const updateCartQty = async (itemId: string, quantity: number) => {
    if (quantity <= 0) {
      await removeFromCart(itemId);
      return;
    }
    if (!user) {
      persistGuestCart(cart.map((i) => (i.id === itemId ? { ...i, quantity } : i)));
      return;
    }
    await supabase.from("cart_items").update({ quantity }).eq("id", itemId);
    await loadSyncedCartAndWishlist(user.id);
  };

  const removeFromCart = async (itemId: string) => {
    if (!user) {
      persistGuestCart(cart.filter((i) => i.id !== itemId));
      return;
    }
    await supabase.from("cart_items").delete().eq("id", itemId);
    await loadSyncedCartAndWishlist(user.id);
  };

  const applyCoupon = async (code: string) => {
    const trimmed = code.trim().toUpperCase();
    const subtotal = cart.reduce(
      (s, i) => s + (Number(i.product.price) + Number(i.variant?.additional_price ?? 0)) * i.quantity,
      0,
    );
    const { data: coupon } = await supabase
      .from("coupons")
      .select("*")
      .ilike("code", trimmed)
      .eq("is_active", true)
      .maybeSingle();

    if (!coupon) return "Invalid or expired coupon";
    if (subtotal < Number(coupon.minimum_order_amount)) {
      return `Minimum order ₹${coupon.minimum_order_amount} required`;
    }
    let calc =
      coupon.discount_type === "percentage"
        ? (subtotal * Number(coupon.discount_value)) / 100
        : Number(coupon.discount_value);
    if (coupon.maximum_discount) calc = Math.min(calc, Number(coupon.maximum_discount));
    setCouponCode(trimmed);
    setDiscount(Math.min(calc, subtotal));
    return null;
  };

  const clearCartLocal = () => {
    setCart([]);
    setCouponCode(null);
    setDiscount(0);
    if (typeof window !== "undefined") localStorage.removeItem("nexora_guest_cart");
  };

  const toggleWishlist = async (product: Product) => {
    const exists = wishlist.some((p) => p.id === product.id);
    if (!user) {
      setWishlist(exists ? wishlist.filter((p) => p.id !== product.id) : [...wishlist, product]);
      return;
    }
    const { data: wlRow } = await supabase.from("wishlists").select("id").eq("user_id", user.id).single();
    if (!wlRow) return;
    if (exists) {
      await supabase.from("wishlist_items").delete().eq("wishlist_id", wlRow.id).eq("product_id", product.id);
    } else {
      await supabase.from("wishlist_items").insert({ wishlist_id: wlRow.id, product_id: product.id });
    }
    await loadSyncedCartAndWishlist(user.id);
  };

  const addToCompare = (product: Product) => {
    if (compareList.some((p) => p.id === product.id)) return "Already in comparison";
    if (compareList.length >= 4) return "Compare up to 4 products";
    setCompareList([...compareList, product]);
    return null;
  };

  const removeFromCompare = (productId: string) => {
    setCompareList(compareList.filter((p) => p.id !== productId));
  };

  return (
    <NexoraContext.Provider
      value={{
        user,
        cart,
        wishlist,
        compareList,
        couponCode,
        discount,
        addToCart,
        updateCartQty,
        removeFromCart,
        applyCoupon,
        clearCartLocal,
        toggleWishlist,
        addToCompare,
        removeFromCompare,
        refreshSyncedState: () => loadSyncedCartAndWishlist(user?.id ?? null),
      }}
    >
      {children}
    </NexoraContext.Provider>
  );
}

export function useNexora() {
  const ctx = useContext(NexoraContext);
  if (!ctx) throw new Error("useNexora must be used inside NexoraProvider");
  return ctx;
}
