"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Trash2 } from "lucide-react";
import { useNexora } from "@/lib/nexora-context";
import { formatInr } from "@/lib/utils";

export default function CartPage() {
  const { cart, updateCartQty, removeFromCart, applyCoupon, couponCode, discount } = useNexora();
  const [codeInput, setCodeInput] = useState("");
  const [couponMsg, setCouponMsg] = useState<string | null>(null);

  const subtotal = cart.reduce(
    (sum, i) => sum + (Number(i.product.price) + Number(i.variant?.additional_price ?? 0)) * i.quantity,
    0,
  );
  const delivery = cart.length === 0 || subtotal - discount >= 2999 ? 0 : 149;
  const total = Math.max(0, subtotal - discount + delivery);

  if (cart.length === 0) {
    return (
      <div className="mx-auto max-w-4xl px-4 py-16 text-center">
        <h1 className="font-display text-3xl font-bold">Your Loadout Cart is Empty</h1>
        <p className="mt-2 text-nexora-muted">Add gaming laptops, peripherals, or custom setups to continue.</p>
        <Link href="/products" className="mt-6 inline-block rounded-xl bg-nexora-lime px-6 py-3 text-sm font-bold text-nexora-bg">
          Browse Hardware
        </Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6 grid gap-8 lg:grid-cols-[1fr_360px]">
      <div className="space-y-4">
        <h1 className="font-display text-3xl font-bold">Shopping Cart ({cart.length})</h1>
        {cart.map((item) => {
          const unitPrice = Number(item.product.price) + Number(item.variant?.additional_price ?? 0);
          return (
            <div key={item.id} className="flex items-center justify-between gap-4 rounded-2xl border border-nexora-border bg-nexora-card p-4">
              <div>
                <Link href={`/products/${item.product.id}`} className="font-display font-bold hover:text-nexora-lime">
                  {item.product.name}
                </Link>
                {item.variant && (
                  <p className="text-xs text-nexora-muted">{item.variant.variant_name}: {item.variant.variant_value}</p>
                )}
                <p className="mt-1 text-sm font-bold text-nexora-lime">{formatInr(unitPrice * item.quantity)}</p>
              </div>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => updateCartQty(item.id, item.quantity - 1)}
                  className="h-8 w-8 rounded-lg border border-nexora-border"
                >
                  -
                </button>
                <span className="w-6 text-center text-sm font-bold">{item.quantity}</span>
                <button
                  type="button"
                  onClick={() => updateCartQty(item.id, item.quantity + 1)}
                  className="h-8 w-8 rounded-lg border border-nexora-border"
                >
                  +
                </button>
                <button type="button" onClick={() => removeFromCart(item.id)} className="ml-2 text-red-400 hover:text-red-300">
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            </div>
          );
        })}
      </div>

      <div className="h-fit space-y-4 rounded-2xl border border-nexora-border bg-nexora-surface p-6">
        <h2 className="font-display text-lg font-bold">Order Summary</h2>
        <form
          onSubmit={async (e) => {
            e.preventDefault();
            const err = await applyCoupon(codeInput);
            setCouponMsg(err ?? "Coupon applied!");
          }}
          className="flex gap-2"
        >
          <input
            value={codeInput}
            onChange={(e) => setCodeInput(e.target.value)}
            placeholder="Coupon (NEXORA10)"
            className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm"
          />
          <button type="submit" className="rounded-xl border border-nexora-border px-4 py-2 text-xs font-bold hover:border-nexora-lime">
            Apply
          </button>
        </form>
        {couponMsg && <p className="text-xs text-nexora-lime">{couponMsg}</p>}

        <div className="space-y-2 border-t border-nexora-border pt-4 text-sm">
          <div className="flex justify-between">
            <span className="text-nexora-muted">Subtotal</span>
            <span>{formatInr(subtotal)}</span>
          </div>
          {discount > 0 && (
            <div className="flex justify-between text-green-400">
              <span>Discount ({couponCode})</span>
              <span>-{formatInr(discount)}</span>
            </div>
          )}
          <div className="flex justify-between">
            <span className="text-nexora-muted">Delivery</span>
            <span>{delivery === 0 ? "FREE" : formatInr(delivery)}</span>
          </div>
          <div className="flex justify-between border-t border-nexora-border pt-3 font-display text-lg font-bold">
            <span>Total</span>
            <span className="text-nexora-lime">{formatInr(total)}</span>
          </div>
        </div>

        <Link
          href="/checkout"
          className="block w-full rounded-xl bg-nexora-lime py-3.5 text-center font-display text-sm font-bold text-nexora-bg hover:opacity-90"
        >
          Proceed to Checkout
        </Link>
      </div>
    </div>
  );
}
