"use client";

import React, { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { SlidersHorizontal } from "lucide-react";
import { getCategories, getProducts } from "@/lib/catalogue";
import type { Category, Product } from "@/lib/types";
import { parseNaturalSearch } from "@/lib/utils";
import { ProductCard } from "@/components/ProductCard";

function ProductsCatalogContent() {
  const params = useSearchParams();
  const initialCategory = params.get("category") ?? "";
  const initialQ = params.get("q") ?? "";

  const [categories, setCategories] = useState<Category[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);

  const [query, setQuery] = useState(initialQ);
  const [categorySlug, setCategorySlug] = useState(initialCategory);
  const [maxPrice, setMaxPrice] = useState<string>("");
  const [minRating, setMinRating] = useState<string>("");
  const [inStockOnly, setInStockOnly] = useState(false);
  const [sortBy, setSortBy] = useState("featured");

  useEffect(() => {
    getCategories().then(setCategories);
  }, []);

  useEffect(() => {
    let active = true;
    setLoading(true);
    const parsed = parseNaturalSearch(query);

    getProducts({
      categorySlug: categorySlug || parsed.categoryHint || undefined,
      query: parsed.keywords || undefined,
      minPrice: parsed.minPrice,
      maxPrice: maxPrice ? Number(maxPrice) : parsed.maxPrice,
      minRating: minRating ? Number(minRating) : undefined,
      inStockOnly,
      sortBy,
    }).then((rows) => {
      if (active) {
        setProducts(rows);
        setLoading(false);
      }
    });

    return () => {
      active = false;
    };
  }, [query, categorySlug, maxPrice, minRating, inStockOnly, sortBy]);

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6">
      <div className="mb-8 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="font-display text-3xl font-bold">Gaming Hardware Catalogue</h1>
          <p className="text-sm text-nexora-muted">Supports natural queries like &ldquo;Gaming mouse under ₹2000&rdquo;</p>
        </div>

        <div className="flex gap-2">
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search gear, brand, or price..."
            className="w-full sm:w-64 rounded-xl border border-nexora-border bg-nexora-surface px-3.5 py-2 text-sm text-white focus:border-nexora-lime focus:outline-none"
          />
          <select
            value={sortBy}
            onChange={(e) => setSortBy(e.target.value)}
            className="rounded-xl border border-nexora-border bg-nexora-surface px-3 py-2 text-sm text-white"
          >
            <option value="featured">Featured</option>
            <option value="price_asc">Price: Low to High</option>
            <option value="price_desc">Price: High to Low</option>
            <option value="rating">Top Rated</option>
          </select>
        </div>
      </div>

      <div className="grid gap-8 lg:grid-cols-[260px_1fr]">
        {/* Sidebar Filters */}
        <aside className="space-y-6 rounded-2xl border border-nexora-border bg-nexora-surface p-5 h-fit">
          <div className="flex items-center gap-2 font-display text-sm font-bold uppercase tracking-wider">
            <SlidersHorizontal className="h-4 w-4 text-nexora-lime" /> Filters
          </div>

          <div>
            <label className="text-xs font-semibold text-nexora-muted">Category</label>
            <select
              value={categorySlug}
              onChange={(e) => setCategorySlug(e.target.value)}
              className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm"
            >
              <option value="">All Categories</option>
              {categories.map((c) => (
                <option key={c.id} value={c.slug}>{c.name}</option>
              ))}
            </select>
          </div>

          <div>
            <label className="text-xs font-semibold text-nexora-muted">Max Price (₹)</label>
            <input
              type="number"
              value={maxPrice}
              onChange={(e) => setMaxPrice(e.target.value)}
              placeholder="e.g. 25000"
              className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm"
            />
          </div>

          <div>
            <label className="text-xs font-semibold text-nexora-muted">Minimum Rating</label>
            <select
              value={minRating}
              onChange={(e) => setMinRating(e.target.value)}
              className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm"
            >
              <option value="">Any Rating</option>
              <option value="4.5">4.5 ★ & above</option>
              <option value="4.0">4.0 ★ & above</option>
            </select>
          </div>

          <label className="flex items-center gap-2 text-sm">
            <input
              type="checkbox"
              checked={inStockOnly}
              onChange={(e) => setInStockOnly(e.target.checked)}
              className="accent-nexora-lime"
            />
            In Stock Only
          </label>

          <button
            type="button"
            onClick={() => {
              setQuery("");
              setCategorySlug("");
              setMaxPrice("");
              setMinRating("");
              setInStockOnly(false);
            }}
            className="w-full rounded-xl border border-nexora-border py-2 text-xs font-semibold text-nexora-muted hover:text-white"
          >
            Reset Filters
          </button>
        </aside>

        {/* Product Grid */}
        <div>
          {loading ? (
            <div className="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
              {Array.from({ length: 6 }).map((_, idx) => (
                <div key={idx} className="h-80 animate-pulse rounded-2xl border border-nexora-border bg-nexora-card" />
              ))}
            </div>
          ) : products.length === 0 ? (
            <div className="rounded-2xl border border-nexora-border bg-nexora-card p-12 text-center">
              <p className="font-display text-lg font-bold">No matching products found</p>
              <p className="mt-1 text-sm text-nexora-muted">Adjust your price range or search filters.</p>
            </div>
          ) : (
            <div className="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
              {products.map((p) => (
                <ProductCard key={p.id} product={p} />
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default function ProductsPage() {
  return (
    <Suspense fallback={<div className="p-8 text-center text-nexora-muted">Loading gear...</div>}>
      <ProductsCatalogContent />
    </Suspense>
  );
}
