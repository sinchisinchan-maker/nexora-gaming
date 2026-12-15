"use client";

import React, { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import Script from "next/script";
import { supabase } from "@/lib/supabase";
import { useNexora } from "@/lib/nexora-context";
import { formatInr } from "@/lib/utils";

interface AddressRow {
  id: string;
  full_name: string;
  phone: string;
  address_line: string;
  city: string;
  state: string;
  postal_code: string;
}

declare global {
  interface Window {
    Razorpay?: new (options: Record<string, unknown>) => { open: () => void };
  }
}

export default function CheckoutPage() {
  const router = useRouter();
  const { user, cart, couponCode, discount, clearCartLocal, refreshSyncedState } = useNexora();
  const [addresses, setAddresses] = useState<AddressRow[]>([]);
  const [selectedAddressId, setSelectedAddressId] = useState("");
  const [paymentMethod, setPaymentMethod] = useState<"razorpay" | "cod">("razorpay");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const [fullName, setFullName] = useState("");
  const [phone, setPhone] = useState("");
  const [line, setLine] = useState("");
  const [city, setCity] = useState("");
  const [stateName, setStateName] = useState("");
  const [pin, setPin] = useState("");

  useEffect(() => {
    if (!user) return;
    supabase
      .from("user_addresses")
      .select("*")
      .eq("user_id", user.id)
      .order("is_default", { ascending: false })
      .then(({ data }) => {
        if (data && data.length > 0) {
          setAddresses(data as AddressRow[]);
          setSelectedAddressId(data[0].id);
        }
      });
  }, [user]);

  const subtotal = cart.reduce(
    (s, i) => s + (Number(i.product.price) + Number(i.variant?.additional_price ?? 0)) * i.quantity,
    0,
  );
  const delivery = cart.length === 0 || subtotal - discount >= 2999 ? 0 : 149;
  const total = Math.max(0, subtotal - discount + delivery);

  const saveAddress = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return;
    const { data, error: err } = await supabase
      .from("user_addresses")
      .insert({
        user_id: user.id,
        full_name: fullName,
        phone,
        address_line: line,
        city,
        state: stateName,
        postal_code: pin,
        is_default: true,
      })
      .select()
      .single();
    if (err) {
      setError(err.message);
      return;
    }
    const created = data as AddressRow;
    setAddresses([created, ...addresses]);
    setSelectedAddressId(created.id);
    setFullName("");
    setPhone("");
    setLine("");
  };

  const handleCheckout = async () => {
    if (!user) {
      router.push("/auth");
      return;
    }
    if (!selectedAddressId) {
      setError("Select or add a delivery address.");
      return;
    }

    setLoading(true);
    setError(null);
    try {
      const { data: orderRes, error: rpcErr } = await supabase.rpc("create_checkout_order", {
        p_address_id: selectedAddressId,
        p_payment_method: paymentMethod,
        p_coupon_code: couponCode,
      });
      if (rpcErr || !orderRes) throw new Error(rpcErr?.message ?? "Order creation failed");

      if (paymentMethod === "cod") {
        clearCartLocal();
        await refreshSyncedState();
        router.push(`/orders?placed=${orderRes.order_number}`);
        return;
      }

      const { data: rzpOrder, error: fnErr } = await supabase.functions.invoke("create-razorpay-order", {
        body: { order_id: orderRes.order_id },
      });
      if (fnErr || !rzpOrder?.razorpay_order_id) {
        throw new Error(fnErr?.message ?? "Failed to initiate Razorpay order");
      }

      if (!window.Razorpay) throw new Error("Razorpay checkout script unavailable");

      const rzp = new window.Razorpay({
        key: rzpOrder.key_id,
        amount: rzpOrder.amount,
        currency: "INR",
        name: "NEXORA GAMING",
        order_id: rzpOrder.razorpay_order_id,
        handler: async (resp: {
          razorpay_order_id: string;
          razorpay_payment_id: string;
          razorpay_signature: string;
        }) => {
          const { error: verifyErr } = await supabase.functions.invoke("verify-razorpay-payment", {
            body: {
              order_id: orderRes.order_id,
              razorpay_order_id: resp.razorpay_order_id,
              razorpay_payment_id: resp.razorpay_payment_id,
              razorpay_signature: resp.razorpay_signature,
            },
          });
          if (verifyErr) {
            setError("Payment verification failed: " + verifyErr.message);
            return;
          }
          clearCartLocal();
          await refreshSyncedState();
          router.push(`/orders?placed=${orderRes.order_number}`);
        },
        theme: { color: "#B6FF3B" },
      });
      rzp.open();
    } catch (err) {
      setError(String(err));
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 sm:px-6 space-y-8">
      <Script src="https://checkout.razorpay.com/v1/checkout.js" strategy="lazyOnload" />
      <h1 className="font-display text-3xl font-bold">Secure Checkout</h1>
      {error && <div className="rounded-xl border border-red-500 bg-red-500/10 p-3 text-sm text-red-400">{error}</div>}

      <div className="grid gap-8 lg:grid-cols-[1fr_340px]">
        <div className="space-y-6">
          <div className="rounded-2xl border border-nexora-border bg-nexora-card p-5 space-y-4">
            <h2 className="font-display text-lg font-bold">1. Delivery Address</h2>
            {addresses.map((a) => (
              <label key={a.id} className="flex items-start gap-3 rounded-xl border border-nexora-border bg-nexora-bg p-3.5 cursor-pointer">
                <input
                  type="radio"
                  name="address"
                  checked={selectedAddressId === a.id}
                  onChange={() => setSelectedAddressId(a.id)}
                  className="mt-1 accent-nexora-lime"
                />
                <div className="text-sm">
                  <div className="font-bold">{a.full_name} • {a.phone}</div>
                  <div className="text-nexora-muted">{a.address_line}, {a.city}, {a.state} - {a.postal_code}</div>
                </div>
              </label>
            ))}

            <form onSubmit={saveAddress} className="grid gap-3 pt-2 sm:grid-cols-2">
              <input required value={fullName} onChange={(e) => setFullName(e.target.value)} placeholder="Full Name" className="rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm" />
              <input required value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="Mobile Number" className="rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm" />
              <input required value={line} onChange={(e) => setLine(e.target.value)} placeholder="Address Line" className="sm:col-span-2 rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm" />
              <input required value={city} onChange={(e) => setCity(e.target.value)} placeholder="City" className="rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm" />
              <input required value={stateName} onChange={(e) => setStateName(e.target.value)} placeholder="State" className="rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm" />
              <input required value={pin} onChange={(e) => setPin(e.target.value)} placeholder="6-digit PIN" className="rounded-xl border border-nexora-border bg-nexora-bg px-3 py-2 text-sm" />
              <button type="submit" className="rounded-xl border border-nexora-lime px-4 py-2 text-xs font-bold text-nexora-lime">
                Save Address
              </button>
            </form>
          </div>

          <div className="rounded-2xl border border-nexora-border bg-nexora-card p-5 space-y-3">
            <h2 className="font-display text-lg font-bold">2. Payment Method</h2>
            <label className="flex items-center gap-3 rounded-xl border border-nexora-border bg-nexora-bg p-3.5 cursor-pointer">
              <input type="radio" checked={paymentMethod === "razorpay"} onChange={() => setPaymentMethod("razorpay")} className="accent-nexora-lime" />
              <span className="text-sm font-medium">Razorpay (UPI / Debit & Credit Cards / NetBanking)</span>
            </label>
            <label className="flex items-center gap-3 rounded-xl border border-nexora-border bg-nexora-bg p-3.5 cursor-pointer">
              <input type="radio" checked={paymentMethod === "cod"} onChange={() => setPaymentMethod("cod")} className="accent-nexora-lime" />
              <span className="text-sm font-medium">Cash on Delivery (COD)</span>
            </label>
          </div>
        </div>

        <div className="h-fit rounded-2xl border border-nexora-border bg-nexora-surface p-6 space-y-4">
          <h2 className="font-display text-lg font-bold">Total Payable</h2>
          <div className="font-display text-3xl font-extrabold text-nexora-lime">{formatInr(total)}</div>
          <p className="text-xs text-nexora-muted">Payments are verified server-side via HMAC signature before confirmation.</p>
          <button
            type="button"
            disabled={loading || cart.length === 0}
            onClick={handleCheckout}
            className="w-full rounded-xl bg-nexora-lime py-3.5 font-display text-sm font-bold text-nexora-bg hover:opacity-90 disabled:opacity-40"
          >
            {loading ? "Processing..." : paymentMethod === "cod" ? "Place COD Order" : "Pay with Razorpay"}
          </button>
        </div>
      </div>
    </div>
  );
}
