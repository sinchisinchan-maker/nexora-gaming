"use client";

import React from "react";
import { useNexora } from "@/lib/nexora-context";
import { ProductCard } from "@/components/ProductCard";

export default function WishlistPage() {
  const { wishlist } = useNexora();

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 space-y-6">
      <h1 className="font-display text-3xl font-bold">Saved Wishlist ({wishlist.length})</h1>
      {wishlist.length === 0 ? (
        <p className="text-sm text-nexora-muted">Your wishlist is empty. Tap the heart icon on any product to track it.</p>
      ) : (
        <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
          {wishlist.map((p) => (
            <ProductCard key={p.id} product={p} />
          ))}
        </div>
      )}
    </div>
  );
}
