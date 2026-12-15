"use client";

import React, { useEffect, useState } from "react";
import { getProducts } from "@/lib/catalogue";
import { supabase } from "@/lib/supabase";
import type { Product } from "@/lib/types";
import { formatInr } from "@/lib/utils";
import { useNexora } from "@/lib/nexora-context";

const SLOTS = [
  { key: "rig", label: "Gaming Laptop / Desktop", slugs: ["gaming-laptops", "gaming-desktops"] },
  { key: "monitor", label: "Gaming Monitor", slugs: ["gaming-monitors"] },
  { key: "keyboard", label: "Gaming Keyboard", slugs: ["gaming-keyboards"] },
  { key: "mouse", label: "Gaming Mouse", slugs: ["gaming-mice"] },
  { key: "headset", label: "Gaming Headset", slugs: ["gaming-headsets"] },
  { key: "chair", label: "Gaming Chair", slugs: ["gaming-chairs"] },
  { key: "accessories", label: "Desk / Controller / Pad", slugs: ["gaming-accessories", "gaming-controllers"] },
];

export default function SetupBuilderPage() {
  const { addToCart, user } = useNexora();
  const [products, setProducts] = useState<Product[]>([]);
  const [selected, setSelected] = useState<Record<string, Product>>({});
  const [status, setStatus] = useState<string | null>(null);

  useEffect(() => {
    getProducts().then(setProducts);
  }, []);

  const totalPrice = Object.values(selected).reduce((sum, p) => sum + Number(p.price), 0);

  const applyPreset = (tier: "Budget" | "Competitive" | "Streamer" | "Ultimate") => {
    const next: Record<string, Product> = {};
    for (const slot of SLOTS) {
      const options = products
        .filter((p) => slot.slugs.includes(p.category?.slug ?? "") && p.stock_quantity > 0)
        .sort((a, b) => Number(a.price) - Number(b.price));
      if (!options.length) continue;
      next[slot.key] = tier === "Budget" ? options[0] : tier === "Competitive" ? options[Math.min(1, options.length - 1)] : options[options.length - 1];
    }
    setSelected(next);
  };

  const handleSave = async () => {
    if (!user) {
      setStatus("Sign in to save your setup.");
      return;
    }
    const items = Object.values(selected);
    if (!items.length) return;
    const { data: setup } = await supabase
      .from("gaming_setups")
      .insert({
        user_id: user.id,
        title: "Custom Web Battlestation",
        description: `Built with ${items.length} components`,
        total_price: totalPrice,
        visibility: "public",
      })
      .select("id")
      .single();

    if (setup?.id) {
      await supabase.from("gaming_setup_items").insert(
        items.map((p) => ({ setup_id: setup.id, product_id: p.id, quantity: 1 })),
      );
      setStatus("Setup saved & published to Community!");
    }
  };

  const handleAddAllToCart = async () => {
    const items = Object.values(selected);
    for (const p of items) {
      await addToCart(p);
    }
    setStatus(`Added ${items.length} setup components to cart!`);
  };

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:px-6 space-y-8">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="font-display text-3xl font-bold">Interactive Gaming Setup Builder</h1>
          <p className="text-sm text-nexora-muted">Choose presets or customize every component from live stock.</p>
        </div>
        <div className="flex flex-wrap gap-2">
          {(["Budget", "Competitive", "Streamer", "Ultimate"] as const).map((tier) => (
            <button
              key={tier}
              type="button"
              onClick={() => applyPreset(tier)}
              className="rounded-xl border border-nexora-border bg-nexora-card px-3.5 py-2 text-xs font-bold hover:border-nexora-lime"
            >
              {tier} Gamer
            </button>
          ))}
        </div>
      </div>

      <div className="grid gap-4">
        {SLOTS.map((slot) => {
          const options = products.filter((p) => slot.slugs.includes(p.category?.slug ?? ""));
          const picked = selected[slot.key];
          return (
            <div
              key={slot.key}
              className="flex flex-col gap-3 rounded-2xl border border-nexora-border bg-nexora-card p-5 sm:flex-row sm:items-center sm:justify-between"
            >
              <div>
                <div className="text-xs font-semibold uppercase tracking-wider text-nexora-muted">{slot.label}</div>
                <div className="mt-1 font-display text-base font-bold">
                  {picked ? picked.name : "No component selected"}
                </div>
                {picked && <div className="text-sm font-bold text-nexora-lime">{formatInr(Number(picked.price))}</div>}
              </div>

              <div className="flex items-center gap-2">
                <select
                  value={picked?.id ?? ""}
                  onChange={(e) => {
                    const found = options.find((o) => o.id === e.target.value);
                    setSelected((prev) => {
                      const copy = { ...prev };
                      if (found) copy[slot.key] = found;
                      else delete copy[slot.key];
                      return copy;
                    });
                  }}
                  className="w-full sm:w-72 rounded-xl border border-nexora-border bg-nexora-surface px-3 py-2 text-sm text-white"
                >
                  <option value="">Select {slot.label}...</option>
                  {options.map((o) => (
                    <option key={o.id} value={o.id}>
                      {o.name} ({formatInr(Number(o.price))})
                    </option>
                  ))}
                </select>
              </div>
            </div>
          );
        })}
      </div>

      <div className="flex flex-col gap-4 rounded-2xl border border-nexora-lime/40 bg-nexora-surface p-6 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="text-xs text-nexora-muted">{Object.keys(selected).length} Components Selected</div>
          <div className="font-display text-3xl font-extrabold text-nexora-lime">{formatInr(totalPrice)}</div>
          {status && <p className="mt-1 text-xs text-nexora-lime">{status}</p>}
        </div>
        <div className="flex flex-wrap gap-3">
          <button
            type="button"
            onClick={handleSave}
            className="rounded-xl border border-nexora-border bg-nexora-card px-5 py-3 text-sm font-bold hover:border-nexora-lime"
          >
            Save & Share Setup
          </button>
          <button
            type="button"
            disabled={Object.keys(selected).length === 0}
            onClick={handleAddAllToCart}
            className="rounded-xl bg-nexora-lime px-6 py-3 text-sm font-bold text-nexora-bg hover:opacity-90 disabled:opacity-40"
          >
            Add Complete Setup to Cart
          </button>
        </div>
      </div>
    </div>
  );
}
