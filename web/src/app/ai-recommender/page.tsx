"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Sparkles } from "lucide-react";
import { getProductById, getProducts } from "@/lib/catalogue";
import { supabase } from "@/lib/supabase";
import { formatInr } from "@/lib/utils";
import { useNexora } from "@/lib/nexora-context";

interface RecommendationItem {
  product_id: string;
  name: string;
  price: number;
  category: string;
  reason: string;
}

export default function AiRecommenderPage() {
  const { addToCart } = useNexora();
  const [budget, setBudget] = useState(50000);
  const [games, setGames] = useState("Valorant, CS2, Apex Legends");
  const [platform, setPlatform] = useState("PC Desktop");
  const [equipment, setEquipment] = useState<string[]>(["mouse", "keyboard", "headset", "monitor"]);
  const [performance, setPerformance] = useState("Competitive 144Hz+");
  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState<{
    summary: string;
    total_price: number;
    recommendations: RecommendationItem[];
  } | null>(null);

  const handleRecommend = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    try {
      const { data, error } = await supabase.functions.invoke("ai-gear-recommender", {
        body: { budget, games, platform, equipment, performance },
      });
      if (!error && data?.recommendations?.length) {
        setResult(data);
        setLoading(false);
        return;
      }
    } catch {
      // Fallback below
    }

    const products = await getProducts({ maxPrice: budget, inStockOnly: true, sortBy: "rating" });
    const picked: RecommendationItem[] = [];
    const usedCats = new Set<string>();
    let total = 0;
    for (const p of products) {
      const slug = p.category?.slug ?? p.id;
      if (usedCats.has(slug)) continue;
      if (total + Number(p.price) <= budget) {
        usedCats.add(slug);
        total += Number(p.price);
        picked.push({
          product_id: p.id,
          name: p.name,
          price: Number(p.price),
          category: p.category?.name ?? "Gaming Gear",
          reason: `${p.brand?.name ?? "Pro"} rated ${Number(p.rating).toFixed(1)}★ for ${games}.`,
        });
      }
      if (picked.length >= 4) break;
    }

    setResult({
      summary: `Recommended real-catalogue loadout for ${games} within ${formatInr(budget)}:`,
      total_price: total,
      recommendations: picked,
    });
    setLoading(false);
  };

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 sm:px-6 space-y-8">
      <div>
        <h1 className="font-display text-3xl font-bold flex items-center gap-2">
          <Sparkles className="h-7 w-7 text-nexora-purple" /> AI Gaming Gear Recommender
        </h1>
        <p className="mt-1 text-sm text-nexora-muted">
          Powered by live Nexora inventory with server-side Gemini AI & rule-based fallback.
        </p>
      </div>

      <form onSubmit={handleRecommend} className="grid gap-5 rounded-2xl border border-nexora-border bg-nexora-card p-6 sm:grid-cols-2">
        <div>
          <label className="text-xs font-bold uppercase text-nexora-muted">1. Budget (₹ INR)</label>
          <input
            type="number"
            value={budget}
            onChange={(e) => setBudget(Number(e.target.value))}
            className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          />
        </div>
        <div>
          <label className="text-xs font-bold uppercase text-nexora-muted">2. Games You Play</label>
          <input
            value={games}
            onChange={(e) => setGames(e.target.value)}
            className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          />
        </div>
        <div>
          <label className="text-xs font-bold uppercase text-nexora-muted">3. Platform</label>
          <select
            value={platform}
            onChange={(e) => setPlatform(e.target.value)}
            className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          >
            <option>PC Desktop</option>
            <option>Gaming Laptop</option>
            <option>Console / Hybrid</option>
          </select>
        </div>
        <div>
          <label className="text-xs font-bold uppercase text-nexora-muted">5. Target Performance</label>
          <select
            value={performance}
            onChange={(e) => setPerformance(e.target.value)}
            className="mt-1.5 w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          >
            <option>Budget Esports</option>
            <option>Competitive 144Hz+</option>
            <option>Pro 240Hz-360Hz / 4K</option>
          </select>
        </div>
        <div className="sm:col-span-2">
          <label className="text-xs font-bold uppercase text-nexora-muted">4. Equipment Needed</label>
          <div className="mt-2 flex flex-wrap gap-2">
            {["laptop", "desktop", "monitor", "keyboard", "mouse", "headset", "chair"].map((item) => {
              const active = equipment.includes(item);
              return (
                <button
                  key={item}
                  type="button"
                  onClick={() =>
                    setEquipment(active ? equipment.filter((x) => x !== item) : [...equipment, item])
                  }
                  className={`rounded-xl border px-3 py-1.5 text-xs font-bold uppercase ${
                    active ? "border-nexora-lime bg-nexora-lime/15 text-nexora-lime" : "border-nexora-border bg-nexora-bg"
                  }`}
                >
                  {item}
                </button>
              );
            })}
          </div>
        </div>
        <div className="sm:col-span-2">
          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-xl bg-nexora-purple py-3.5 font-display text-sm font-bold text-white hover:opacity-90"
          >
            {loading ? "Analyzing Catalogue..." : "Generate AI Loadout"}
          </button>
        </div>
      </form>

      {result && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-nexora-lime/40 bg-nexora-surface p-5">
            <p className="text-sm font-medium">{result.summary}</p>
            <span className="font-display text-2xl font-extrabold text-nexora-lime">
              {formatInr(result.total_price)}
            </span>
          </div>

          <div className="grid gap-4 md:grid-cols-2">
            {result.recommendations.map((rec) => (
              <div key={rec.product_id} className="rounded-2xl border border-nexora-border bg-nexora-card p-5 space-y-3">
                <div className="flex justify-between gap-2">
                  <Link href={`/products/${rec.product_id}`} className="font-display font-bold hover:text-nexora-lime">
                    {rec.name}
                  </Link>
                  <span className="font-bold text-nexora-lime">{formatInr(rec.price)}</span>
                </div>
                <p className="text-xs text-nexora-muted">{rec.reason}</p>
                <button
                  type="button"
                  onClick={async () => {
                    const p = await getProductById(rec.product_id);
                    if (p) await addToCart(p);
                  }}
                  className="rounded-xl bg-nexora-lime px-4 py-2 text-xs font-bold text-nexora-bg"
                >
                  Add to Cart
                </button>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
