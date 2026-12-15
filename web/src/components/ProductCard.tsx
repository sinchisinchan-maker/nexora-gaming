"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Heart, Scale, ShoppingCart, Star } from "lucide-react";
import type { Product } from "@/lib/types";
import { discountPercent, formatInr } from "@/lib/utils";
import { useNexora } from "@/lib/nexora-context";

export function ProductCard({ product }: { product: Product }) {
  const { addToCart, toggleWishlist, wishlist, addToCompare } = useNexora();
  const [feedback, setFeedback] = useState<string | null>(null);
  const isWishlisted = wishlist.some((w) => w.id === product.id);
  const discount = discountPercent(Number(product.price), product.original_price ? Number(product.original_price) : null);
  const imgUrl = product.images?.[0]?.image_url;

  return (
    <div className="group flex flex-col overflow-hidden rounded-2xl border border-nexora-border bg-nexora-card transition-all hover:border-nexora-lime/60">
      <div className="relative aspect-[4/3] overflow-hidden bg-nexora-surface">
        <Link href={`/products/${product.id}`}>
          {imgUrl ? (
            <img
              src={imgUrl}
              alt={product.name}
              className="h-full w-full object-cover transition-transform duration-300 group-hover:scale-105"
            />
          ) : (
            <div className="flex h-full items-center justify-center text-nexora-muted">NEXORA GEAR</div>
          )}
        </Link>
        {discount > 0 && (
          <span className="absolute left-3 top-3 rounded-lg bg-nexora-lime px-2 py-0.5 text-xs font-extrabold text-nexora-bg">
            -{discount}%
          </span>
        )}
        <button
          type="button"
          onClick={() => toggleWishlist(product)}
          aria-label="Toggle wishlist"
          className="absolute right-3 top-3 rounded-full bg-nexora-bg/75 p-2 text-white hover:text-nexora-lime"
        >
          <Heart className={`h-4 w-4 ${isWishlisted ? "fill-red-500 text-red-500" : ""}`} />
        </button>
      </div>

      <div className="flex flex-1 flex-col p-4">
        <span className="text-[11px] font-bold uppercase tracking-wider text-nexora-purple">
          {product.brand?.name ?? "NEXORA"}
        </span>
        <Link href={`/products/${product.id}`} className="mt-1 line-clamp-2 font-display text-base font-semibold text-white hover:text-nexora-lime">
          {product.name}
        </Link>

        <div className="mt-2 flex items-center justify-between text-xs text-nexora-muted">
          <span className="flex items-center gap-1">
            <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-400" />
            {Number(product.rating).toFixed(1)}
          </span>
          <button
            type="button"
            onClick={() => {
              const msg = addToCompare(product);
              setFeedback(msg ?? "Added to Compare");
              setTimeout(() => setFeedback(null), 1800);
            }}
            className="flex items-center gap-1 hover:text-white"
          >
            <Scale className="h-3.5 w-3.5" /> Compare
          </button>
        </div>

        <div className="mt-auto pt-4 flex items-end justify-between gap-2">
          <div>
            <div className="font-display text-lg font-bold text-nexora-lime">
              {formatInr(Number(product.price))}
            </div>
            {product.original_price && Number(product.original_price) > Number(product.price) && (
              <div className="text-xs text-nexora-muted line-through">
                {formatInr(Number(product.original_price))}
              </div>
            )}
          </div>
          <button
            type="button"
            disabled={product.stock_quantity <= 0}
            onClick={async () => {
              const err = await addToCart(product);
              setFeedback(err ?? "Added!");
              setTimeout(() => setFeedback(null), 1800);
            }}
            className="flex items-center gap-1.5 rounded-xl bg-nexora-lime px-3 py-2 text-xs font-bold text-nexora-bg hover:opacity-90 disabled:bg-nexora-border disabled:text-nexora-muted"
          >
            <ShoppingCart className="h-4 w-4" />
            {product.stock_quantity > 0 ? "Add" : "Sold Out"}
          </button>
        </div>
        {feedback && <p className="mt-2 text-xs text-nexora-lime">{feedback}</p>}
      </div>
    </div>
  );
}
