import React from "react";
import Link from "next/link";
import { ArrowRight, Cpu, Flame, Sparkles, ShieldCheck, Wrench } from "lucide-react";
import { getCategories, getProducts } from "@/lib/catalogue";
import { ProductCard } from "@/components/ProductCard";

export const dynamic = "force-dynamic";

export default async function HomePage() {
  const [categories, products] = await Promise.all([getCategories(), getProducts()]);
  const featured = products.filter((p) => p.is_featured).slice(0, 4);
  const trending = products.slice(0, 8);

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 space-y-16">
      {/* Hero Section */}
      <section className="relative overflow-hidden rounded-3xl border border-nexora-purple/40 bg-gradient-to-br from-[#121721] via-[#0F131B] to-[#1E1233] p-8 sm:p-12 lg:p-16">
        <div className="max-w-2xl space-y-6">
          <span className="inline-flex items-center gap-2 rounded-full border border-nexora-lime/40 bg-nexora-lime/10 px-4 py-1 text-xs font-bold uppercase tracking-widest text-nexora-lime">
            <Flame className="h-3.5 w-3.5" /> LEVEL UP YOUR GAME.
          </span>
          <h1 className="font-display text-4xl font-extrabold tracking-tight text-white sm:text-5xl lg:text-6xl">
            GEAR UP. GAME ON. <span className="text-nexora-lime">DOMINATE.</span>
          </h1>
          <p className="text-base text-nexora-muted sm:text-lg">
            Custom liquid-cooled RTX rigs, 360Hz QD-OLED monitors, and 8KHz wireless esports gear engineered for zero compromise.
          </p>
          <div className="flex flex-wrap gap-3">
            <Link
              href="/products"
              className="inline-flex items-center gap-2 rounded-xl bg-nexora-lime px-6 py-3.5 font-display text-sm font-bold text-nexora-bg hover:opacity-90"
            >
              Shop Hardware <ArrowRight className="h-4 w-4" />
            </Link>
            <Link
              href="/ai-recommender"
              className="inline-flex items-center gap-2 rounded-xl border border-nexora-border bg-nexora-card px-6 py-3.5 font-display text-sm font-bold text-white hover:border-nexora-purple"
            >
              <Sparkles className="h-4 w-4 text-nexora-purple" /> AI Gear Advisor
            </Link>
            <Link
              href="/setup-builder"
              className="inline-flex items-center gap-2 rounded-xl border border-nexora-border bg-nexora-surface px-6 py-3.5 font-display text-sm font-bold text-white hover:border-nexora-lime"
            >
              <Wrench className="h-4 w-4 text-nexora-lime" /> Setup Builder
            </Link>
          </div>
        </div>
      </section>

      {/* Categories */}
      <section className="space-y-6">
        <div className="flex items-center justify-between">
          <h2 className="font-display text-2xl font-bold">Browse by Arsenal</h2>
          <Link href="/products" className="text-sm font-medium text-nexora-lime hover:underline">
            View All →
          </Link>
        </div>
        {categories.length === 0 ? (
          <div className="rounded-2xl border border-nexora-border bg-nexora-card p-6 text-sm text-nexora-muted">
            Connect your Supabase project in <code className="text-nexora-lime">.env.local</code> and run{" "}
            <code>backend/supabase/seed.sql</code> to display live categories & products.
          </div>
        ) : (
          <div className="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-5">
            {categories.map((cat) => (
              <Link
                key={cat.id}
                href={`/products?category=${cat.slug}`}
                className="group rounded-2xl border border-nexora-border bg-nexora-card p-5 transition hover:border-nexora-lime"
              >
                <Cpu className="h-6 w-6 text-nexora-lime" />
                <h3 className="mt-3 font-display text-sm font-bold text-white group-hover:text-nexora-lime">
                  {cat.name}
                </h3>
                <p className="mt-1 line-clamp-2 text-xs text-nexora-muted">{cat.description}</p>
              </Link>
            ))}
          </div>
        )}
      </section>

      {/* Featured Products */}
      {featured.length > 0 && (
        <section className="space-y-6">
          <div className="flex items-center justify-between">
            <h2 className="font-display text-2xl font-bold">Featured Flagships</h2>
            <Link href="/products" className="text-sm font-medium text-nexora-lime hover:underline">
              Explore Store →
            </Link>
          </div>
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {featured.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
      )}

      {/* Setup Builder & AI Assistant Dual Promo */}
      <section className="grid gap-6 md:grid-cols-2">
        <div className="rounded-2xl border border-nexora-lime/40 bg-nexora-card p-8">
          <span className="font-promo text-xs font-bold uppercase tracking-widest text-nexora-lime">
            INTERACTIVE CONFIGURATOR
          </span>
          <h3 className="mt-2 font-display text-2xl font-bold">Gaming Setup Builder</h3>
          <p className="mt-2 text-sm text-nexora-muted">
            Pair RTX desktops, QD-OLED monitors, keyboards & chairs with instant pricing and one-click cart checkout.
          </p>
          <Link
            href="/setup-builder"
            className="mt-5 inline-flex items-center gap-2 rounded-xl bg-nexora-lime px-5 py-2.5 text-sm font-bold text-nexora-bg"
          >
            Launch Builder <ArrowRight className="h-4 w-4" />
          </Link>
        </div>

        <div className="rounded-2xl border border-nexora-purple/40 bg-nexora-card p-8">
          <span className="font-promo text-xs font-bold uppercase tracking-widest text-nexora-purple">
            AI SHOPPING ASSISTANT
          </span>
          <h3 className="mt-2 font-display text-2xl font-bold">AI Gaming Gear Recommender</h3>
          <p className="mt-2 text-sm text-nexora-muted">
            Tell us your budget (e.g. ₹50,000) and favorite FPS or RPG titles — get a tailored real-stock loadout.
          </p>
          <Link
            href="/ai-recommender"
            className="mt-5 inline-flex items-center gap-2 rounded-xl bg-nexora-purple px-5 py-2.5 text-sm font-bold text-white"
          >
            Ask AI Advisor <Sparkles className="h-4 w-4" />
          </Link>
        </div>
      </section>

      {/* Trending / Best Sellers */}
      {trending.length > 0 && (
        <section className="space-y-6">
          <div className="flex items-center justify-between">
            <h2 className="font-display text-2xl font-bold">Trending & Best Sellers</h2>
            <Link href="/deals" className="text-sm font-medium text-nexora-lime hover:underline">
              See Deal Radar →
            </Link>
          </div>
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {trending.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
      )}

      {/* Trust & Brands */}
      <section className="grid gap-4 rounded-2xl border border-nexora-border bg-nexora-surface p-6 sm:grid-cols-3">
        <div className="flex items-start gap-3">
          <ShieldCheck className="h-6 w-6 text-nexora-lime shrink-0" />
          <div>
            <h4 className="font-display text-sm font-bold">100% Authentic Warranty</h4>
            <p className="text-xs text-nexora-muted">Official brand warranties across ASUS ROG, Razer, Logitech G, MSI & Secretlab.</p>
          </div>
        </div>
        <div className="flex items-start gap-3">
          <ZapIcon />
          <div>
            <h4 className="font-display text-sm font-bold">Server-Verified Razorpay Checkout</h4>
            <p className="text-xs text-nexora-muted">UPI, Cards, NetBanking & Cash on Delivery with instant order tracking.</p>
          </div>
        </div>
        <div className="flex items-start gap-3">
          <Sparkles className="h-6 w-6 text-nexora-purple shrink-0" />
          <div>
            <h4 className="font-display text-sm font-bold">Nexora Gamer XP Loyalty</h4>
            <p className="text-xs text-nexora-muted">Earn XP on every order and verified review to unlock Legend perks.</p>
          </div>
        </div>
      </section>
    </div>
  );
}

function ZapIcon() {
  return <Flame className="h-6 w-6 text-nexora-lime shrink-0" />;
}
