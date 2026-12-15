"use client";

import React, { useEffect, useState } from "react";
import { Flame } from "lucide-react";
import { supabase, isSupabaseConfigured } from "@/lib/supabase";
import { getProducts } from "@/lib/catalogue";
import type { Product } from "@/lib/types";
import { formatInr } from "@/lib/utils";
import { ProductCard } from "@/components/ProductCard";

interface FlashSale {
  id: string;
  title: string;
  end_time: string;
  discount_percentage: number;
}

export default function DealsPage() {
  const [sales, setSales] = useState<FlashSale[]>([]);
  const [discounted, setDiscounted] = useState<Product[]>([]);
  const [now, setNow] = useState(Date.now());

  useEffect(() => {
    const t = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(t);
  }, []);

  useEffect(() => {
    if (isSupabaseConfigured) {
      const iso = new Date().toISOString();
      supabase
        .from("flash_sales")
        .select("*")
        .eq("is_active", true)
        .lte("start_time", iso)
        .gte("end_time", iso)
        .then(({ data }) => {
          if (data) setSales(data as FlashSale[]);
        });
    }
    getProducts().then((rows) =>
      setDiscounted(rows.filter((p) => p.original_price && Number(p.original_price) > Number(p.price))),
    );
  }, []);

  const countdown = (iso: string) => {
    const diff = new Date(iso).getTime() - now;
    if (diff <= 0) return "Ended";
    const h = Math.floor(diff / 3600000);
    const m = Math.floor((diff % 3600000) / 60000);
    const s = Math.floor((diff % 60000) / 1000);
    return `${h}h ${String(m).padStart(2, "0")}m ${String(s).padStart(2, "0")}s`;
  };

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 space-y-10">
      <div className="flex items-center gap-3">
        <Flame className="h-7 w-7 text-nexora-lime" />
        <h1 className="font-display text-3xl font-bold">Deal Radar</h1>
      </div>

      {sales.length > 0 && (
        <div className="grid gap-4 md:grid-cols-2">
          {sales.map((s) => (
            <div key={s.id} className="rounded-2xl border border-nexora-lime/50 bg-nexora-card p-6 flex items-center justify-between gap-4">
              <div>
                <h2 className="font-display text-lg font-bold">{s.title}</h2>
                <p className="text-sm text-amber-400 font-semibold">Ends in {countdown(s.end_time)}</p>
              </div>
              <span className="rounded-xl bg-nexora-lime px-3.5 py-2 font-display text-sm font-extrabold text-nexora-bg">
                {s.discount_percentage}% OFF
              </span>
            </div>
          ))}
        </div>
      )}

      <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
        {discounted.map((p) => (
          <ProductCard key={p.id} product={p} />
        ))}
      </div>
      {discounted.length === 0 && (
        <p className="text-sm text-nexora-muted">Active flash deals & discounted hardware from Supabase appear here (sample savings like {formatInr(3500)} off bundles).</p>
      )}
    </div>
  );
}
