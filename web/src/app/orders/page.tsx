"use client";

import React, { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { useNexora } from "@/lib/nexora-context";
import { formatInr } from "@/lib/utils";

interface OrderRow {
  id: string;
  order_number: string;
  total_amount: number;
  order_status: string;
  payment_status: string;
  created_at: string;
  shipments?: { tracking_number?: string; courier_name?: string }[];
}

function OrdersContent() {
  const { user } = useNexora();
  const params = useSearchParams();
  const placed = params.get("placed");
  const [orders, setOrders] = useState<OrderRow[]>([]);

  const load = () => {
    if (!user) return;
    supabase
      .from("orders")
      .select("*, shipments(*)")
      .eq("user_id", user.id)
      .order("created_at", { ascending: false })
      .then(({ data }) => {
        if (data) setOrders(data as OrderRow[]);
      });
  };

  useEffect(() => {
    load();
  }, [user]);

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 sm:px-6 space-y-6">
      <h1 className="font-display text-3xl font-bold">My Orders & Tracking</h1>
      {placed && (
        <div className="rounded-2xl border border-green-500 bg-green-500/10 p-4 text-sm text-green-300">
          Order <strong>{placed}</strong> confirmed! You earned Nexora XP.
        </div>
      )}
      {orders.length === 0 ? (
        <p className="text-sm text-nexora-muted">No orders found yet.</p>
      ) : (
        <div className="space-y-4">
          {orders.map((o) => (
            <div key={o.id} className="rounded-2xl border border-nexora-border bg-nexora-card p-5 space-y-2">
              <div className="flex flex-wrap justify-between gap-2">
                <span className="font-display text-lg font-bold">{o.order_number}</span>
                <span className="font-bold text-nexora-lime">{formatInr(Number(o.total_amount))}</span>
              </div>
              <div className="text-xs text-nexora-muted uppercase">
                Order: {o.order_status.replaceAll("_", " ")} • Payment: {o.payment_status}
              </div>
              {o.shipments?.[0]?.tracking_number && (
                <div className="text-xs text-nexora-muted">
                  Tracking: {o.shipments[0].tracking_number} ({o.shipments[0].courier_name})
                </div>
              )}
              {["order_placed", "confirmed", "packed"].includes(o.order_status) && (
                <button
                  type="button"
                  onClick={async () => {
                    await supabase.rpc("cancel_customer_order", { p_order_id: o.id });
                    load();
                  }}
                  className="mt-2 rounded-xl border border-red-500/50 px-3 py-1.5 text-xs font-bold text-red-400"
                >
                  Cancel Order
                </button>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

export default function OrdersPage() {
  return (
    <Suspense fallback={<div className="p-8 text-center text-nexora-muted">Loading orders...</div>}>
      <OrdersContent />
    </Suspense>
  );
}
