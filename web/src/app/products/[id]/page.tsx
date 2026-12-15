"use client";

import React, { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { Heart, Scale, ShieldCheck, ShoppingCart, Star, Truck } from "lucide-react";
import { getProductById, getProducts } from "@/lib/catalogue";
import { supabase } from "@/lib/supabase";
import type { Product, ProductVariant } from "@/lib/types";
import { formatInr } from "@/lib/utils";
import { useNexora } from "@/lib/nexora-context";
import { ProductCard } from "@/components/ProductCard";

interface ReviewRow {
  id: string;
  rating: number;
  review_text: string;
  created_at: string;
  profile?: { full_name?: string } | null;
}

export default function ProductDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { addToCart, toggleWishlist, wishlist, addToCompare } = useNexora();

  const [product, setProduct] = useState<Product | null>(null);
  const [related, setRelated] = useState<Product[]>([]);
  const [reviews, setReviews] = useState<ReviewRow[]>([]);
  const [activeImage, setActiveImage] = useState(0);
  const [selectedVariant, setSelectedVariant] = useState<ProductVariant | null>(null);
  const [msg, setMsg] = useState<string | null>(null);

  useEffect(() => {
    if (!id) return;
    getProductById(id).then((prod) => {
      setProduct(prod);
      if (prod?.variants?.length) setSelectedVariant(prod.variants[0]);
      if (prod?.category?.slug) {
        getProducts({ categorySlug: prod.category.slug }).then((rows) =>
          setRelated(rows.filter((r) => r.id !== prod.id).slice(0, 4)),
        );
      }
    });

    supabase
      .from("product_reviews")
      .select("id, rating, review_text, created_at, profile:profiles(full_name)")
      .eq("product_id", id)
      .order("created_at", { ascending: false })
      .then(({ data }) => {
        if (data) setReviews(data as unknown as ReviewRow[]);
      });
  }, [id]);

  if (!product) {
    return <div className="mx-auto max-w-7xl p-10 text-center text-nexora-muted">Loading product details...</div>;
  }

  const images = product.images?.map((i) => i.image_url) ?? [];
  const effectivePrice = Number(product.price) + Number(selectedVariant?.additional_price ?? 0);
  const effectiveStock = selectedVariant?.stock_quantity ?? product.stock_quantity;
  const isWishlisted = wishlist.some((w) => w.id === product.id);

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 space-y-14">
      <div className="grid gap-10 lg:grid-cols-2">
        {/* Gallery */}
        <div className="space-y-3">
          <div className="aspect-[4/3] overflow-hidden rounded-2xl border border-nexora-border bg-nexora-card">
            {images[activeImage] ? (
              <img src={images[activeImage]} alt={product.name} className="h-full w-full object-cover" />
            ) : (
              <div className="flex h-full items-center justify-center text-nexora-muted">NEXORA HARDWARE</div>
            )}
          </div>
          {images.length > 1 && (
            <div className="flex gap-3 overflow-x-auto">
              {images.map((url, idx) => (
                <button
                  key={url + idx}
                  type="button"
                  onClick={() => setActiveImage(idx)}
                  className={`h-20 w-24 shrink-0 overflow-hidden rounded-xl border ${
                    activeImage === idx ? "border-nexora-lime" : "border-nexora-border"
                  }`}
                >
                  <img src={url} alt="" className="h-full w-full object-cover" />
                </button>
              ))}
            </div>
          )}
        </div>

        {/* Details */}
        <div className="space-y-5">
          <div className="text-xs font-bold uppercase tracking-widest text-nexora-purple">
            {product.brand?.name} • {product.category?.name}
          </div>
          <h1 className="font-display text-3xl font-bold">{product.name}</h1>

          <div className="flex items-center gap-4 text-sm text-nexora-muted">
            <span className="flex items-center gap-1 text-amber-400 font-semibold">
              <Star className="h-4 w-4 fill-current" /> {Number(product.rating).toFixed(1)}
            </span>
            <span>SKU: {product.sku}</span>
            <span className={effectiveStock > 0 ? "text-green-400" : "text-red-400"}>
              {effectiveStock > 0 ? `In Stock (${effectiveStock})` : "Out of Stock"}
            </span>
          </div>

          <div className="flex items-baseline gap-3">
            <span className="font-display text-3xl font-extrabold text-nexora-lime">
              {formatInr(effectivePrice)}
            </span>
            {product.original_price && Number(product.original_price) > Number(product.price) && (
              <span className="text-base text-nexora-muted line-through">
                {formatInr(Number(product.original_price))}
              </span>
            )}
          </div>

          <p className="text-sm leading-relaxed text-nexora-muted">{product.description}</p>

          {product.variants && product.variants.length > 0 && (
            <div>
              <h3 className="text-xs font-bold uppercase tracking-wider text-nexora-muted">Configuration</h3>
              <div className="mt-2 flex flex-wrap gap-2">
                {product.variants.map((v) => (
                  <button
                    key={v.id}
                    type="button"
                    onClick={() => setSelectedVariant(v)}
                    className={`rounded-xl border px-3.5 py-2 text-xs font-semibold ${
                      selectedVariant?.id === v.id
                        ? "border-nexora-lime bg-nexora-lime/15 text-nexora-lime"
                        : "border-nexora-border bg-nexora-card text-white"
                    }`}
                  >
                    {v.variant_value}
                    {Number(v.additional_price) > 0 ? ` (+${formatInr(Number(v.additional_price))})` : ""}
                  </button>
                ))}
              </div>
            </div>
          )}

          <div className="flex flex-wrap gap-3 pt-2">
            <button
              type="button"
              disabled={effectiveStock <= 0}
              onClick={async () => {
                const err = await addToCart(product, selectedVariant);
                setMsg(err ?? "Added to cart!");
              }}
              className="flex flex-1 items-center justify-center gap-2 rounded-xl bg-nexora-lime px-6 py-3.5 font-display text-sm font-bold text-nexora-bg hover:opacity-90 disabled:bg-nexora-border"
            >
              <ShoppingCart className="h-4 w-4" /> Add to Cart
            </button>
            <button
              type="button"
              onClick={() => toggleWishlist(product)}
              className="rounded-xl border border-nexora-border bg-nexora-card px-4 py-3.5 hover:border-nexora-lime"
            >
              <Heart className={`h-5 w-5 ${isWishlisted ? "fill-red-500 text-red-500" : ""}`} />
            </button>
            <button
              type="button"
              onClick={() => setMsg(addToCompare(product) ?? "Added to Comparison Arena")}
              className="rounded-xl border border-nexora-border bg-nexora-card px-4 py-3.5 hover:border-nexora-purple"
            >
              <Scale className="h-5 w-5" />
            </button>
          </div>
          {msg && <p className="text-sm font-medium text-nexora-lime">{msg}</p>}

          <div className="space-y-2 rounded-2xl border border-nexora-border bg-nexora-surface p-4 text-sm">
            <div className="flex items-center gap-2">
              <ShieldCheck className="h-4 w-4 text-nexora-lime" /> {product.warranty}
            </div>
            <div className="flex items-center gap-2">
              <Truck className="h-4 w-4 text-nexora-purple" /> Free Express Delivery above ₹2,999
            </div>
          </div>

          {product.specifications && product.specifications.length > 0 && (
            <div className="rounded-2xl border border-nexora-border bg-nexora-card p-5">
              <h3 className="font-display text-sm font-bold uppercase tracking-wider">Specifications</h3>
              <dl className="mt-3 divide-y divide-nexora-border text-sm">
                {product.specifications.map((s) => (
                  <div key={s.specification_name} className="flex justify-between py-2">
                    <dt className="text-nexora-muted">{s.specification_name}</dt>
                    <dd className="font-medium text-white">{s.specification_value}</dd>
                  </div>
                ))}
              </dl>
            </div>
          )}
        </div>
      </div>

      {/* Reviews */}
      <section className="space-y-4">
        <h2 className="font-display text-2xl font-bold">Verified Gamer Reviews</h2>
        {reviews.length === 0 ? (
          <p className="text-sm text-nexora-muted">No verified reviews yet.</p>
        ) : (
          <div className="grid gap-4 md:grid-cols-2">
            {reviews.map((r) => (
              <div key={r.id} className="rounded-2xl border border-nexora-border bg-nexora-card p-4">
                <div className="flex justify-between text-sm font-semibold">
                  <span>{r.profile?.full_name || "Nexora Gamer"}</span>
                  <span className="text-amber-400">{r.rating} ★</span>
                </div>
                <p className="mt-2 text-sm text-nexora-muted">{r.review_text}</p>
              </div>
            ))}
          </div>
        )}
      </section>

      {related.length > 0 && (
        <section className="space-y-4">
          <h2 className="font-display text-2xl font-bold">Related Gear</h2>
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {related.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
