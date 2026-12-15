"use client";

import React from "react";
import Link from "next/link";
import { X } from "lucide-react";
import { useNexora } from "@/lib/nexora-context";
import { formatInr } from "@/lib/utils";

export default function ComparePage() {
  const { compareList, removeFromCompare } = useNexora();

  if (compareList.length === 0) {
    return (
      <div className="mx-auto max-w-4xl px-4 py-16 text-center">
        <h1 className="font-display text-3xl font-bold">Comparison Arena</h1>
        <p className="mt-2 text-nexora-muted">Add up to 4 products from the store to benchmark specs side-by-side.</p>
        <Link href="/products" className="mt-6 inline-block rounded-xl bg-nexora-lime px-6 py-3 text-sm font-bold text-nexora-bg">
          Browse Gear
        </Link>
      </div>
    );
  }

  const lowestPrice = Math.min(...compareList.map((p) => Number(p.price)));
  const highestRating = Math.max(...compareList.map((p) => Number(p.rating)));
  const specKeys = Array.from(
    new Set(compareList.flatMap((p) => p.specifications?.map((s) => s.specification_name) ?? [])),
  );

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 space-y-6">
      <h1 className="font-display text-3xl font-bold">Comparison Arena ({compareList.length}/4)</h1>
      <div className="overflow-x-auto rounded-2xl border border-nexora-border bg-nexora-card">
        <table className="w-full min-w-[640px] text-left text-sm">
          <thead className="border-b border-nexora-border bg-nexora-surface">
            <tr>
              <th className="p-4 text-nexora-muted">Specification</th>
              {compareList.map((p) => (
                <th key={p.id} className="p-4">
                  <div className="flex items-start justify-between gap-2">
                    <Link href={`/products/${p.id}`} className="font-display font-bold hover:text-nexora-lime">
                      {p.name}
                    </Link>
                    <button type="button" onClick={() => removeFromCompare(p.id)} className="text-nexora-muted hover:text-white">
                      <X className="h-4 w-4" />
                    </button>
                  </div>
                </th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y divide-nexora-border">
            <tr>
              <td className="p-4 text-nexora-muted">Brand</td>
              {compareList.map((p) => <td key={p.id} className="p-4">{p.brand?.name ?? "Nexora"}</td>)}
            </tr>
            <tr>
              <td className="p-4 text-nexora-muted">Price</td>
              {compareList.map((p) => (
                <td key={p.id} className={`p-4 font-bold ${Number(p.price) === lowestPrice ? "text-nexora-lime" : ""}`}>
                  {formatInr(Number(p.price))}
                </td>
              ))}
            </tr>
            <tr>
              <td className="p-4 text-nexora-muted">Rating</td>
              {compareList.map((p) => (
                <td key={p.id} className={`p-4 font-bold ${Number(p.rating) === highestRating ? "text-amber-400" : ""}`}>
                  {Number(p.rating).toFixed(1)} ★
                </td>
              ))}
            </tr>
            <tr>
              <td className="p-4 text-nexora-muted">Warranty</td>
              {compareList.map((p) => <td key={p.id} className="p-4">{p.warranty}</td>)}
            </tr>
            {specKeys.map((key) => (
              <tr key={key}>
                <td className="p-4 text-nexora-muted">{key}</td>
                {compareList.map((p) => (
                  <td key={p.id} className="p-4">
                    {p.specifications?.find((s) => s.specification_name === key)?.specification_value ?? "—"}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
