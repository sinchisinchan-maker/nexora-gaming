import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

async function computeHmacSha256Hex(secret: string, message: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(message));
  return Array.from(new Uint8Array(sig))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing authorization header" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const razorpaySecret = Deno.env.get("RAZORPAY_KEY_SECRET");

    if (!razorpaySecret) {
      return new Response(JSON.stringify({ error: "RAZORPAY_KEY_SECRET missing" }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { order_id, razorpay_order_id, razorpay_payment_id, razorpay_signature } = await req.json();
    if (!order_id || !razorpay_order_id || !razorpay_payment_id || !razorpay_signature) {
      return new Response(JSON.stringify({ error: "Missing payment verification fields" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: order, error: orderErr } = await adminClient
      .from("orders")
      .select("id, user_id, order_number, total_amount, payment_status")
      .eq("id", order_id)
      .eq("user_id", userData.user.id)
      .single();

    if (orderErr || !order) {
      return new Response(JSON.stringify({ error: "Order not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Verify HMAC-SHA256 signature on server
    const expectedSignature = await computeHmacSha256Hex(
      razorpaySecret,
      `${razorpay_order_id}|${razorpay_payment_id}`,
    );

    if (expectedSignature !== razorpay_signature) {
      await adminClient.from("payments").insert({
        order_id: order.id,
        user_id: userData.user.id,
        payment_provider: "razorpay",
        payment_reference: razorpay_payment_id,
        amount: order.total_amount,
        payment_status: "failed",
      });

      await adminClient
        .from("orders")
        .update({ payment_status: "failed", updated_at: new Date().toISOString() })
        .eq("id", order.id);

      return new Response(JSON.stringify({ verified: false, error: "Signature mismatch" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const verifiedAt = new Date().toISOString();

    await adminClient
      .from("payments")
      .update({
        payment_reference: razorpay_payment_id,
        payment_status: "captured",
        verified_at: verifiedAt,
      })
      .eq("order_id", order.id)
      .eq("payment_reference", razorpay_order_id);

    await adminClient
      .from("orders")
      .update({
        payment_status: "paid",
        order_status: "confirmed",
        updated_at: verifiedAt,
      })
      .eq("id", order.id);

    await adminClient
      .from("shipments")
      .update({ shipment_status: "confirmed", updated_at: verifiedAt })
      .eq("order_id", order.id);

    const xpEarned = Math.max(10, Math.floor(Number(order.total_amount) / 100));
    await adminClient.rpc("award_xp", {
      p_user_id: userData.user.id,
      p_xp_amount: xpEarned,
      p_type: "purchase",
      p_description: `Verified payment for order ${order.order_number}`,
    });

    await adminClient.from("notifications").insert({
      user_id: userData.user.id,
      title: `Payment Verified • ${order.order_number}`,
      message: `₹${order.total_amount} received via Razorpay. Your gear is confirmed!`,
      type: "payment",
    });

    return new Response(
      JSON.stringify({
        verified: true,
        order_id: order.id,
        order_number: order.order_number,
        xp_earned: xpEarned,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
