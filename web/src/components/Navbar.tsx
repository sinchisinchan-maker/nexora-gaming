"use client";

import React, { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  Zap,
  Search,
  ShoppingCart,
  Heart,
  User,
  Menu,
  X,
  Scale,
} from "lucide-react";
import { useNexora } from "@/lib/nexora-context";

export function Navbar() {
  const router = useRouter();
  const { cart, wishlist, compareList, user } = useNexora();
  const [query, setQuery] = useState("");
  const [mobileOpen, setMobileOpen] = useState(false);

  const cartCount = cart.reduce((sum, i) => sum + i.quantity, 0);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    router.push(`/products?q=${encodeURIComponent(query.trim())}`);
    setMobileOpen(false);
  };

  return (
    <header className="sticky top-0 z-40 border-b border-nexora-border bg-nexora-bg/95 backdrop-blur">
      {/* Promotional Announcement Bar */}
      <div className="bg-nexora-purple/20 border-b border-nexora-purple/30 px-4 py-1.5 text-center text-xs font-medium text-white">
        FREE EXPRESS SHIPPING ABOVE ₹2,999 • USE CODE{" "}
        <span className="font-bold text-nexora-lime">NEXORA10</span> FOR 10% OFF
      </div>

      <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-3 sm:px-6">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={() => setMobileOpen(!mobileOpen)}
            className="rounded-lg border border-nexora-border p-2 text-nexora-muted hover:text-white lg:hidden"
            aria-label="Toggle Menu"
          >
            {mobileOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
          </button>

          <Link href="/" className="flex items-center gap-2.5">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-nexora-lime text-nexora-bg">
              <Zap className="h-5 w-5 fill-current" />
            </span>
            <span className="font-display text-lg font-bold tracking-tight text-white">
              NEXORA <span className="text-nexora-lime">GAMING</span>
            </span>
          </Link>
        </div>

        <nav className="hidden items-center gap-6 text-sm font-medium text-nexora-muted lg:flex">
          <Link href="/products" className="hover:text-nexora-lime transition-colors">
            Shop Gear
          </Link>
          <Link href="/setup-builder" className="hover:text-nexora-lime transition-colors">
            Setup Builder
          </Link>
          <Link href="/ai-recommender" className="hover:text-nexora-lime transition-colors">
            AI Recommender
          </Link>
          <Link href="/deals" className="hover:text-nexora-lime transition-colors">
            Deal Radar
          </Link>
          <Link href="/community" className="hover:text-nexora-lime transition-colors">
            Community
          </Link>
        </nav>

        <form onSubmit={handleSearch} className="hidden flex-1 max-w-xs md:flex">
          <div className="relative w-full">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-nexora-muted" />
            <input
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder='Try "mouse under ₹2000"'
              className="w-full rounded-xl border border-nexora-border bg-nexora-surface py-2 pl-9 pr-3 text-sm text-white placeholder:text-nexora-muted focus:border-nexora-lime focus:outline-none"
            />
          </div>
        </form>

        <div className="flex items-center gap-2 sm:gap-3">
          {compareList.length > 0 && (
            <Link
              href="/compare"
              className="relative rounded-xl border border-nexora-purple/60 bg-nexora-purple/15 p-2 text-white hover:bg-nexora-purple/30"
              title="Comparison Arena"
            >
              <Scale className="h-5 w-5" />
              <span className="absolute -right-1.5 -top-1.5 flex h-4 w-4 items-center justify-center rounded-full bg-nexora-purple text-[10px] font-bold">
                {compareList.length}
              </span>
            </Link>
          )}
          <Link
            href="/wishlist"
            className="relative rounded-xl border border-nexora-border bg-nexora-surface p-2 text-nexora-muted hover:text-white"
            title="Wishlist"
          >
            <Heart className="h-5 w-5" />
            {wishlist.length > 0 && (
              <span className="absolute -right-1.5 -top-1.5 flex h-4 w-4 items-center justify-center rounded-full bg-nexora-lime text-[10px] font-bold text-nexora-bg">
                {wishlist.length}
              </span>
            )}
          </Link>
          <Link
            href="/cart"
            className="relative rounded-xl border border-nexora-border bg-nexora-surface p-2 text-nexora-muted hover:text-white"
            title="Shopping Cart"
          >
            <ShoppingCart className="h-5 w-5" />
            {cartCount > 0 && (
              <span className="absolute -right-1.5 -top-1.5 flex h-4 w-4 items-center justify-center rounded-full bg-nexora-lime text-[10px] font-bold text-nexora-bg">
                {cartCount}
              </span>
            )}
          </Link>
          <Link
            href={user ? "/account" : "/auth"}
            className="flex items-center gap-1.5 rounded-xl border border-nexora-border bg-nexora-surface px-3 py-2 text-sm font-medium text-white hover:border-nexora-lime"
          >
            <User className="h-4 w-4 text-nexora-lime" />
            <span className="hidden sm:inline">{user ? "Account" : "Sign In"}</span>
          </Link>
        </div>
      </div>

      {mobileOpen && (
        <div className="border-t border-nexora-border bg-nexora-surface px-4 py-4 lg:hidden">
          <form onSubmit={handleSearch} className="mb-4">
            <input
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder='Search e.g. "Gaming mouse under ₹2000"'
              className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm text-white"
            />
          </form>
          <div className="grid grid-cols-2 gap-2 text-sm font-medium">
            <Link href="/products" onClick={() => setMobileOpen(false)} className="rounded-lg bg-nexora-card p-2.5">
              Shop Gear
            </Link>
            <Link href="/setup-builder" onClick={() => setMobileOpen(false)} className="rounded-lg bg-nexora-card p-2.5">
              Setup Builder
            </Link>
            <Link href="/ai-recommender" onClick={() => setMobileOpen(false)} className="rounded-lg bg-nexora-card p-2.5">
              AI Recommender
            </Link>
            <Link href="/deals" onClick={() => setMobileOpen(false)} className="rounded-lg bg-nexora-card p-2.5">
              Deal Radar
            </Link>
            <Link href="/community" onClick={() => setMobileOpen(false)} className="rounded-lg bg-nexora-card p-2.5">
              Community
            </Link>
            <Link href="/orders" onClick={() => setMobileOpen(false)} className="rounded-lg bg-nexora-card p-2.5">
              My Orders
            </Link>
          </div>
        </div>
      )}
    </header>
  );
}
