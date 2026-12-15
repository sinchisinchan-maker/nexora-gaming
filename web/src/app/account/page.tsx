"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { useNexora } from "@/lib/nexora-context";

export default function AccountPage() {
  const router = useRouter();
  const { user } = useNexora();
  const [profile, setProfile] = useState<{ full_name: string; gamer_level: string; xp_points: number } | null>(null);

  useEffect(() => {
    if (!user) return;
    supabase
      .from("profiles")
      .select("full_name, gamer_level, xp_points")
      .eq("id", user.id)
      .maybeSingle()
      .then(({ data }) => {
        if (data) setProfile(data);
      });
  }, [user]);

  if (!user) {
    return (
      <div className="mx-auto max-w-md px-4 py-16 text-center space-y-4">
        <h1 className="font-display text-2xl font-bold">Sign in to Your Gamer Account</h1>
        <Link href="/auth" className="inline-block rounded-xl bg-nexora-lime px-6 py-3 text-sm font-bold text-nexora-bg">
          Sign In / Register
        </Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-4xl px-4 py-8 sm:px-6 space-y-6">
      <div className="rounded-2xl border border-nexora-purple/40 bg-nexora-card p-6 flex flex-wrap items-center justify-between gap-4">
        <div>
          <div className="text-xs font-bold uppercase text-nexora-lime">{profile?.gamer_level ?? "Rookie"}</div>
          <h1 className="font-display text-2xl font-bold">{profile?.full_name || user.email}</h1>
          <p className="text-sm text-nexora-muted">{profile?.xp_points ?? 0} Nexora XP</p>
        </div>
        <button
          type="button"
          onClick={async () => {
            await supabase.auth.signOut();
            router.push("/");
          }}
          className="rounded-xl border border-red-500/40 px-4 py-2 text-xs font-bold text-red-400"
        >
          Logout
        </button>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        <Link href="/orders" className="rounded-2xl border border-nexora-border bg-nexora-surface p-5 hover:border-nexora-lime">
          <h2 className="font-display font-bold">My Orders</h2>
          <p className="mt-1 text-xs text-nexora-muted">Track shipments & manage returns</p>
        </Link>
        <Link href="/wishlist" className="rounded-2xl border border-nexora-border bg-nexora-surface p-5 hover:border-nexora-lime">
          <h2 className="font-display font-bold">Wishlist</h2>
          <p className="mt-1 text-xs text-nexora-muted">Saved hardware & alerts</p>
        </Link>
        <Link href="/setup-builder" className="rounded-2xl border border-nexora-border bg-nexora-surface p-5 hover:border-nexora-lime">
          <h2 className="font-display font-bold">Setup Builder</h2>
          <p className="mt-1 text-xs text-nexora-muted">Customize & save rigs</p>
        </Link>
      </div>
    </div>
  );
}
