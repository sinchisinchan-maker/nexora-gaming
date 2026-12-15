"use client";

import React, { useEffect, useState } from "react";
import { supabase, isSupabaseConfigured } from "@/lib/supabase";
import { formatInr } from "@/lib/utils";
import { useNexora } from "@/lib/nexora-context";

interface SetupRow {
  id: string;
  title: string;
  description?: string;
  total_price: number;
  image_url?: string;
  profile?: { full_name?: string };
}

export default function CommunityPage() {
  const { user } = useNexora();
  const [setups, setSetups] = useState<SetupRow[]>([]);
  const [title, setTitle] = useState("");
  const [desc, setDesc] = useState("");
  const [msg, setMsg] = useState<string | null>(null);

  const loadSetups = () => {
    if (!isSupabaseConfigured) return;
    supabase
      .from("gaming_setups")
      .select("id, title, description, total_price, image_url, profile:profiles(full_name)")
      .in("visibility", ["public", "approved"])
      .order("created_at", { ascending: false })
      .then(({ data }) => {
        if (data) setSetups(data as unknown as SetupRow[]);
      });
  };

  useEffect(() => {
    loadSetups();
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) {
      setMsg("Please sign in to post your gaming setup.");
      return;
    }
    await supabase.from("gaming_setups").insert({
      user_id: user.id,
      title: title.trim(),
      description: desc.trim(),
      total_price: 0,
      visibility: "public",
    });
    setTitle("");
    setDesc("");
    setMsg("Setup published!");
    loadSetups();
  };

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 space-y-10">
      <div>
        <h1 className="font-display text-3xl font-bold">Gaming Setup Community</h1>
        <p className="text-sm text-nexora-muted">Explore real battlestations built by Nexora gamers.</p>
      </div>

      <form onSubmit={handleCreate} className="rounded-2xl border border-nexora-border bg-nexora-card p-5 space-y-3">
        <h2 className="font-display text-base font-bold">Share Your Setup</h2>
        <div className="grid gap-3 sm:grid-cols-2">
          <input
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="Setup Title (e.g. Dual OLED RTX 4080 Desk)"
            required
            className="rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          />
          <input
            value={desc}
            onChange={(e) => setDesc(e.target.value)}
            placeholder="Describe your peripherals & specs"
            className="rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          />
        </div>
        <button type="submit" className="rounded-xl bg-nexora-lime px-5 py-2.5 text-xs font-bold text-nexora-bg">
          Publish Setup
        </button>
        {msg && <p className="text-xs text-nexora-lime">{msg}</p>}
      </form>

      <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        {setups.map((s) => (
          <div key={s.id} className="overflow-hidden rounded-2xl border border-nexora-border bg-nexora-card">
            {s.image_url && <img src={s.image_url} alt={s.title} className="h-48 w-full object-cover" />}
            <div className="p-5 space-y-2">
              <div className="flex justify-between gap-2">
                <h3 className="font-display font-bold">{s.title}</h3>
                <span className="text-sm font-bold text-nexora-lime">{formatInr(Number(s.total_price))}</span>
              </div>
              <p className="text-xs text-nexora-muted">by {s.profile?.full_name || "Nexora Builder"}</p>
              {s.description && <p className="text-sm text-nexora-muted">{s.description}</p>}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
