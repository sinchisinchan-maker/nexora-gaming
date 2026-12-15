"use client";

import React, { useCallback, useEffect, useState } from "react";
import {
  BarChart3,
  Box,
  LogOut,
  Menu,
  PackageCheck,
  ShieldAlert,
  Tag,
  Ticket,
  X,
  Zap,
} from "lucide-react";
import { formatInr, isPrivilegedRole, isSupabaseConfigured, supabase } from "@/lib/supabase";

type Tab = "overview" | "products" | "orders" | "promotions" | "support" | "moderation";

interface ProductRow {
  id: string;
  name: string;
  sku: string;
  price: number;
  stock_quantity: number;
  is_active: boolean;
  category?: { name: string };
  brand?: { name: string };
}

interface OrderRow {
  id: string;
  order_number: string;
  total_amount: number;
  order_status: string;
  payment_status: string;
  created_at: string;
}

interface CouponRow {
  id: string;
  code: string;
  discount_type: string;
  discount_value: number;
  is_active: boolean;
}

interface TicketRow {
  id: string;
  subject: string;
  description: string;
  status: string;
}

interface ReportRow {
  id: string;
  setup_id: string;
  reason: string;
  status: string;
}

export default function AdminDashboardPage() {
  const [tab, setTab] = useState<Tab>("overview");
  const [drawerOpen, setDrawerOpen] = useState(false);

  const [authChecked, setAuthChecked] = useState(false);
  const [adminUserId, setAdminUserId] = useState<string | null>(null);
  const [adminRole, setAdminRole] = useState<string | null>(null);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [authError, setAuthError] = useState<string | null>(null);

  const [products, setProducts] = useState<ProductRow[]>([]);
  const [orders, setOrders] = useState<OrderRow[]>([]);
  const [coupons, setCoupons] = useState<CouponRow[]>([]);
  const [tickets, setTickets] = useState<TicketRow[]>([]);
  const [reports, setReports] = useState<ReportRow[]>([]);
  const [auditLogs, setAuditLogs] = useState<{ id: string; action: string; entity_type: string; created_at: string }[]>([]);

  const [newCouponCode, setNewCouponCode] = useState("");
  const [newCouponVal, setNewCouponVal] = useState("10");

  const loadAll = useCallback(async () => {
    if (!isSupabaseConfigured) return;
    const [p, o, c, t, r, a] = await Promise.all([
      supabase.from("products").select("id, name, sku, price, stock_quantity, is_active, category:categories(name), brand:brands(name)").order("created_at", { ascending: false }),
      supabase.from("orders").select("*").order("created_at", { ascending: false }),
      supabase.from("coupons").select("*").order("created_at", { ascending: false }),
      supabase.from("support_tickets").select("*").order("created_at", { ascending: false }),
      supabase.from("setup_gallery_reports").select("*").order("created_at", { ascending: false }),
      supabase.from("audit_logs").select("id, action, entity_type, created_at").order("created_at", { ascending: false }).limit(15),
    ]);
    if (p.data) setProducts(p.data as unknown as ProductRow[]);
    if (o.data) setOrders(o.data as OrderRow[]);
    if (c.data) setCoupons(c.data as CouponRow[]);
    if (t.data) setTickets(t.data as TicketRow[]);
    if (r.data) setReports(r.data as ReportRow[]);
    if (a.data) setAuditLogs(a.data);
  }, []);

  const verifySession = useCallback(async () => {
    if (!isSupabaseConfigured) {
      setAuthChecked(true);
      return;
    }
    const { data } = await supabase.auth.getUser();
    if (!data.user) {
      setAdminUserId(null);
      setAdminRole(null);
      setAuthChecked(true);
      return;
    }
    const { data: profile } = await supabase.from("profiles").select("role").eq("id", data.user.id).maybeSingle();
    setAdminUserId(data.user.id);
    setAdminRole(profile?.role ?? null);
    setAuthChecked(true);
    if (isPrivilegedRole(profile?.role)) {
      loadAll();
    }
  }, [loadAll]);

  useEffect(() => {
    verifySession();
  }, [verifySession]);

  const recordAudit = async (action: string, entityType: string, entityId: string) => {
    if (!adminUserId) return;
    await supabase.from("audit_logs").insert({
      admin_id: adminUserId,
      action,
      entity_type: entityType,
      entity_id: entityId,
    });
  };

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setAuthError(null);
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) {
      setAuthError(error.message);
      return;
    }
    await verifySession();
  };

  if (!authChecked) {
    return <div className="flex min-h-screen items-center justify-center text-nexora-muted">Verifying admin credentials...</div>;
  }

  if (isSupabaseConfigured && (!adminUserId || !isPrivilegedRole(adminRole))) {
    return (
      <div className="flex min-h-screen items-center justify-center p-4">
        <div className="w-full max-w-md rounded-2xl border border-nexora-border bg-nexora-card p-7 space-y-5">
          <div className="flex items-center gap-2.5">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-nexora-lime text-nexora-bg">
              <Zap className="h-5 w-5 fill-current" />
            </span>
            <div>
              <h1 className="text-lg font-bold">NEXORA ADMIN CONSOLE</h1>
              <p className="text-xs text-nexora-muted">Role-verified Supabase RBAC access</p>
            </div>
          </div>

          {adminUserId && !isPrivilegedRole(adminRole) && (
            <div className="rounded-xl border border-red-500/50 bg-red-500/10 p-3 text-xs text-red-300">
              Account signed in, but role is <strong>{adminRole ?? "customer"}</strong>. Admin or moderator role required in <code>public.profiles</code>.
            </div>
          )}

          <form onSubmit={handleLogin} className="space-y-3">
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="Admin Email"
              className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
            />
            <input
              type="password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Password"
              className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
            />
            <button type="submit" className="w-full rounded-xl bg-nexora-lime py-3 text-sm font-bold text-nexora-bg">
              Sign In to Admin Console
            </button>
          </form>
          {authError && <p className="text-xs text-red-400">{authError}</p>}
        </div>
      </div>
    );
  }

  const revenue = orders
    .filter((o) => o.order_status !== "cancelled")
    .reduce((sum, o) => sum + Number(o.total_amount), 0);
  const lowStockCount = products.filter((p) => p.stock_quantity <= 5).length;

  const navItems: { id: Tab; label: string; icon: React.ReactNode }[] = [
    { id: "overview", label: "Overview", icon: <BarChart3 className="h-4 w-4" /> },
    { id: "products", label: "Inventory & Catalogue", icon: <Box className="h-4 w-4" /> },
    { id: "orders", label: "Orders & Shipments", icon: <PackageCheck className="h-4 w-4" /> },
    { id: "promotions", label: "Coupons & Deals", icon: <Tag className="h-4 w-4" /> },
    { id: "support", label: "Support Tickets", icon: <Ticket className="h-4 w-4" /> },
    { id: "moderation", label: "Moderation & Audits", icon: <ShieldAlert className="h-4 w-4" /> },
  ];

  return (
    <div className="min-h-screen lg:grid lg:grid-cols-[260px_1fr]">
      {/* Sidebar */}
      <aside className={`fixed inset-y-0 left-0 z-40 w-64 border-r border-nexora-border bg-nexora-surface p-5 transition-transform lg:static lg:translate-x-0 ${drawerOpen ? "translate-x-0" : "-translate-x-full"}`}>
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-nexora-lime text-nexora-bg">
              <Zap className="h-4 w-4 fill-current" />
            </span>
            <span className="font-bold tracking-tight">NEXORA ADMIN</span>
          </div>
          <button type="button" onClick={() => setDrawerOpen(false)} className="lg:hidden">
            <X className="h-5 w-5" />
          </button>
        </div>

        <nav className="mt-8 space-y-1.5">
          {navItems.map((item) => (
            <button
              key={item.id}
              type="button"
              onClick={() => {
                setTab(item.id);
                setDrawerOpen(false);
              }}
              className={`flex w-full items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium transition ${
                tab === item.id
                  ? "bg-nexora-lime text-nexora-bg font-bold"
                  : "text-nexora-muted hover:bg-nexora-card hover:text-white"
              }`}
            >
              {item.icon}
              {item.label}
            </button>
          ))}
        </nav>

        <button
          type="button"
          onClick={async () => {
            await supabase.auth.signOut();
            verifySession();
          }}
          className="mt-10 flex w-full items-center gap-2 rounded-xl border border-nexora-border px-3.5 py-2.5 text-xs font-semibold text-red-400 hover:bg-red-500/10"
        >
          <LogOut className="h-4 w-4" /> Sign Out
        </button>
      </aside>

      {/* Main Content */}
      <div className="flex flex-col">
        <header className="flex items-center justify-between border-b border-nexora-border bg-nexora-bg px-6 py-4">
          <div className="flex items-center gap-3">
            <button type="button" onClick={() => setDrawerOpen(true)} className="rounded-lg border border-nexora-border p-2 lg:hidden">
              <Menu className="h-5 w-5" />
            </button>
            <h1 className="text-xl font-bold capitalize">{tab.replace("_", " ")}</h1>
          </div>
          {!isSupabaseConfigured && (
            <span className="rounded-lg border border-amber-500/50 bg-amber-500/10 px-3 py-1 text-xs text-amber-300">
              Preview Mode (Configure .env.local for live Supabase data)
            </span>
          )}
        </header>

        <main className="flex-1 p-6 space-y-6">
          {tab === "overview" && (
            <>
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
                <KpiCard label="Gross Revenue" value={formatInr(revenue)} accent="text-nexora-lime" />
                <KpiCard label="Total Orders" value={String(orders.length)} />
                <KpiCard label="Active SKUs" value={String(products.length)} />
                <KpiCard label="Low Stock Alerts" value={String(lowStockCount)} accent={lowStockCount > 0 ? "text-amber-400" : undefined} />
              </div>

              <div className="rounded-2xl border border-nexora-border bg-nexora-card p-5">
                <h2 className="text-base font-bold mb-3">Recent Admin Audit Logs</h2>
                {auditLogs.length === 0 ? (
                  <p className="text-sm text-nexora-muted">Audit logs appear here as admins update products, orders, and moderation actions.</p>
                ) : (
                  <div className="divide-y divide-nexora-border text-sm">
                    {auditLogs.map((log) => (
                      <div key={log.id} className="flex justify-between py-2.5">
                        <span>{log.action} ({log.entity_type})</span>
                        <span className="text-xs text-nexora-muted">{new Date(log.created_at).toLocaleString()}</span>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </>
          )}

          {tab === "products" && (
            <div className="overflow-x-auto rounded-2xl border border-nexora-border bg-nexora-card">
              <table className="w-full min-w-[700px] text-left text-sm">
                <thead className="border-b border-nexora-border bg-nexora-surface text-nexora-muted">
                  <tr>
                    <th className="p-4">Product</th>
                    <th className="p-4">SKU</th>
                    <th className="p-4">Price</th>
                    <th className="p-4">Stock</th>
                    <th className="p-4">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-nexora-border">
                  {products.map((p) => (
                    <tr key={p.id}>
                      <td className="p-4 font-medium">{p.name}</td>
                      <td className="p-4 text-nexora-muted">{p.sku}</td>
                      <td className="p-4 font-bold text-nexora-lime">{formatInr(Number(p.price))}</td>
                      <td className="p-4">{p.stock_quantity}</td>
                      <td className="p-4 flex gap-2">
                        <button
                          type="button"
                          onClick={async () => {
                            await supabase.from("products").update({ stock_quantity: p.stock_quantity + 5 }).eq("id", p.id);
                            await supabase.from("inventory_logs").insert({ product_id: p.id, quantity_changed: 5, change_reason: "Admin restock +5" });
                            await recordAudit("Restocked +5 units", "product", p.id);
                            loadAll();
                          }}
                          className="rounded-lg border border-nexora-lime/50 px-2.5 py-1 text-xs font-bold text-nexora-lime"
                        >
                          +5 Stock
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {tab === "orders" && (
            <div className="overflow-x-auto rounded-2xl border border-nexora-border bg-nexora-card">
              <table className="w-full min-w-[720px] text-left text-sm">
                <thead className="border-b border-nexora-border bg-nexora-surface text-nexora-muted">
                  <tr>
                    <th className="p-4">Order #</th>
                    <th className="p-4">Total</th>
                    <th className="p-4">Payment</th>
                    <th className="p-4">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-nexora-border">
                  {orders.map((o) => (
                    <tr key={o.id}>
                      <td className="p-4 font-bold">{o.order_number}</td>
                      <td className="p-4 text-nexora-lime font-bold">{formatInr(Number(o.total_amount))}</td>
                      <td className="p-4 uppercase text-xs">{o.payment_status}</td>
                      <td className="p-4">
                        <select
                          value={o.order_status}
                          onChange={async (e) => {
                            const status = e.target.value;
                            await supabase.from("orders").update({ order_status: status }).eq("id", o.id);
                            await supabase.from("shipments").update({ shipment_status: status }).eq("order_id", o.id);
                            await recordAudit(`Order status -> ${status}`, "order", o.id);
                            loadAll();
                          }}
                          className="rounded-lg border border-nexora-border bg-nexora-bg px-2.5 py-1 text-xs"
                        >
                          {["order_placed", "confirmed", "packed", "shipped", "out_for_delivery", "delivered", "cancelled"].map((s) => (
                            <option key={s} value={s}>{s}</option>
                          ))}
                        </select>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {tab === "promotions" && (
            <div className="space-y-6">
              <form
                onSubmit={async (e) => {
                  e.preventDefault();
                  if (!newCouponCode.trim()) return;
                  await supabase.from("coupons").insert({
                    code: newCouponCode.trim().toUpperCase(),
                    discount_type: "percentage",
                    discount_value: Number(newCouponVal),
                    minimum_order_amount: 1000,
                    expiry_date: new Date(Date.now() + 30 * 86400000).toISOString(),
                    is_active: true,
                  });
                  setNewCouponCode("");
                  loadAll();
                }}
                className="flex flex-wrap gap-3 rounded-2xl border border-nexora-border bg-nexora-card p-5"
              >
                <input
                  value={newCouponCode}
                  onChange={(e) => setNewCouponCode(e.target.value)}
                  placeholder="Coupon Code (e.g. VALORANT20)"
                  className="rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2 text-sm"
                />
                <input
                  type="number"
                  value={newCouponVal}
                  onChange={(e) => setNewCouponVal(e.target.value)}
                  placeholder="% Off"
                  className="w-28 rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2 text-sm"
                />
                <button type="submit" className="rounded-xl bg-nexora-lime px-5 py-2 text-xs font-bold text-nexora-bg">
                  Create Coupon
                </button>
              </form>

              <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
                {coupons.map((c) => (
                  <div key={c.id} className="rounded-2xl border border-nexora-border bg-nexora-card p-4 flex justify-between items-center">
                    <div>
                      <div className="font-bold text-nexora-lime">{c.code}</div>
                      <div className="text-xs text-nexora-muted">{c.discount_value} ({c.discount_type})</div>
                    </div>
                    <button
                      type="button"
                      onClick={async () => {
                        await supabase.from("coupons").update({ is_active: !c.is_active }).eq("id", c.id);
                        loadAll();
                      }}
                      className="rounded-lg border border-nexora-border px-2.5 py-1 text-xs"
                    >
                      {c.is_active ? "Active" : "Paused"}
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}

          {tab === "support" && (
            <div className="space-y-3">
              {tickets.map((t) => (
                <div key={t.id} className="rounded-2xl border border-nexora-border bg-nexora-card p-4 flex justify-between gap-4">
                  <div>
                    <div className="font-bold">{t.subject}</div>
                    <p className="text-xs text-nexora-muted mt-1">{t.description}</p>
                  </div>
                  <select
                    value={t.status}
                    onChange={async (e) => {
                      await supabase.from("support_tickets").update({ status: e.target.value }).eq("id", t.id);
                      loadAll();
                    }}
                    className="h-fit rounded-lg border border-nexora-border bg-nexora-bg px-2.5 py-1 text-xs"
                  >
                    {["open", "in_progress", "resolved", "closed"].map((s) => (
                      <option key={s} value={s}>{s}</option>
                    ))}
                  </select>
                </div>
              ))}
              {tickets.length === 0 && <p className="text-sm text-nexora-muted">No open support tickets.</p>}
            </div>
          )}

          {tab === "moderation" && (
            <div className="space-y-3">
              {reports.map((r) => (
                <div key={r.id} className="rounded-2xl border border-nexora-border bg-nexora-card p-4 flex items-center justify-between gap-4">
                  <div>
                    <div className="font-bold text-sm">Setup Report: {r.reason}</div>
                    <div className="text-xs text-nexora-muted">Status: {r.status}</div>
                  </div>
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={async () => {
                        await supabase.from("gaming_setups").update({ visibility: "flagged" }).eq("id", r.setup_id);
                        await supabase.from("setup_gallery_reports").update({ status: "action_taken" }).eq("id", r.id);
                        await recordAudit("Flagged community setup", "gaming_setup", r.setup_id);
                        loadAll();
                      }}
                      className="rounded-lg border border-red-500/50 px-3 py-1 text-xs text-red-400"
                    >
                      Hide Setup
                    </button>
                    <button
                      type="button"
                      onClick={async () => {
                        await supabase.from("setup_gallery_reports").update({ status: "dismissed" }).eq("id", r.id);
                        loadAll();
                      }}
                      className="rounded-lg border border-nexora-border px-3 py-1 text-xs"
                    >
                      Dismiss
                    </button>
                  </div>
                </div>
              ))}
              {reports.length === 0 && <p className="text-sm text-nexora-muted">No pending community reports.</p>}
            </div>
          )}
        </main>
      </div>
    </div>
  );
}

function KpiCard({ label, value, accent }: { label: string; value: string; accent?: string }) {
  return (
    <div className="rounded-2xl border border-nexora-border bg-nexora-card p-5">
      <div className="text-xs font-semibold uppercase tracking-wider text-nexora-muted">{label}</div>
      <div className={`mt-2 text-2xl font-extrabold ${accent ?? "text-white"}`}>{value}</div>
    </div>
  );
}
