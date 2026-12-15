"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Zap } from "lucide-react";

export function Footer() {
  const [email, setEmail] = useState("");
  const [subscribed, setSubscribed] = useState(false);

  return (
    <footer className="border-t border-nexora-border bg-nexora-surface mt-20">
      <div className="mx-auto grid max-w-7xl gap-10 px-4 py-14 sm:grid-cols-2 sm:px-6 lg:grid-cols-4">
        <div>
          <div className="flex items-center gap-2">
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-nexora-lime text-nexora-bg">
              <Zap className="h-4 w-4 fill-current" />
            </span>
            <span className="font-display text-lg font-bold">NEXORA GAMING</span>
          </div>
          <p className="mt-3 text-sm text-nexora-muted">
            LEVEL UP YOUR GAME. India&apos;s premier destination for pro-grade laptops, custom rigs, and esports hardware.
          </p>
        </div>

        <div>
          <h4 className="font-display text-sm font-semibold uppercase tracking-wider text-white">Hardware</h4>
          <ul className="mt-3 space-y-2 text-sm text-nexora-muted">
            <li><Link href="/products?category=gaming-laptops" className="hover:text-nexora-lime">Gaming Laptops</Link></li>
            <li><Link href="/products?category=gaming-desktops" className="hover:text-nexora-lime">Gaming Desktops</Link></li>
            <li><Link href="/products?category=gaming-monitors" className="hover:text-nexora-lime">OLED Monitors</Link></li>
            <li><Link href="/products?category=gaming-mice" className="hover:text-nexora-lime">8KHz Esports Mice</Link></li>
          </ul>
        </div>

        <div>
          <h4 className="font-display text-sm font-semibold uppercase tracking-wider text-white">Arena</h4>
          <ul className="mt-3 space-y-2 text-sm text-nexora-muted">
            <li><Link href="/setup-builder" className="hover:text-nexora-lime">Setup Builder</Link></li>
            <li><Link href="/ai-recommender" className="hover:text-nexora-lime">AI Gear Recommender</Link></li>
            <li><Link href="/deals" className="hover:text-nexora-lime">Deal Radar</Link></li>
            <li><Link href="/orders" className="hover:text-nexora-lime">Order Tracking</Link></li>
          </ul>
        </div>

        <div>
          <h4 className="font-display text-sm font-semibold uppercase tracking-wider text-white">Drop Alerts</h4>
          <p className="mt-2 text-sm text-nexora-muted">Get early access to RTX drops & flash sales.</p>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              if (email.trim()) setSubscribed(true);
            }}
            className="mt-3 flex gap-2"
          >
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="gamer@nexora.gg"
              required
              className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm text-white focus:border-nexora-lime focus:outline-none"
            />
            <button
              type="submit"
              className="rounded-xl bg-nexora-lime px-4 py-2 text-sm font-bold text-nexora-bg hover:opacity-90"
            >
              Join
            </button>
          </form>
          {subscribed && <p className="mt-2 text-xs text-green-400">Subscribed to Nexora Drop Alerts!</p>}
        </div>
      </div>
      <div className="border-t border-nexora-border py-4 text-center text-xs text-nexora-muted">
        © {new Date().getFullYear()} NEXORA GAMING. All rights reserved.
      </div>
    </footer>
  );
}
