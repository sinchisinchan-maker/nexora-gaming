import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface CatalogueProduct {
  id: string;
  name: string;
  slug: string;
  price: number;
  rating: number;
  stock_quantity: number;
  description: string;
  category?: { name: string; slug: string };
  brand?: { name: string };
  images?: { image_url: string }[];
}

function ruleBasedRecommend(
  products: CatalogueProduct[],
  budget: number,
  games: string,
  platform: string,
  equipment: string[],
  performance: string,
) {
  const inStock = products.filter((p) => p.stock_quantity > 0 && p.price <= budget);
  const desired = equipment.map((e) => e.toLowerCase());

  const scored = inStock.map((p) => {
    let score = Number(p.rating) * 10;
    const catSlug = p.category?.slug?.toLowerCase() ?? "";
    const catName = p.category?.name?.toLowerCase() ?? "";
    const text = `${p.name} ${p.description}`.toLowerCase();

    if (desired.some((d) => catSlug.includes(d) || catName.includes(d))) score += 35;
    if (games.toLowerCase().includes("fps") && (text.includes("240hz") || text.includes("360hz") || text.includes("superlight") || text.includes("rapid trigger"))) {
      score += 25;
    }
    if (platform.toLowerCase().includes("laptop") && catSlug.includes("laptop")) score += 30;
    if (performance.toLowerCase().includes("ultra") || performance.toLowerCase().includes("pro")) {
      score += p.price / 10000;
    }
    return { product: p, score };
  });

  scored.sort((a, b) => b.score - a.score);

  const selected: CatalogueProduct[] = [];
  const usedCategories = new Set<string>();
  let runningTotal = 0;

  for (const item of scored) {
    const cat = item.product.category?.slug ?? item.product.id;
    if (usedCategories.has(cat) && desired.length > 1) continue;
    if (runningTotal + Number(item.product.price) <= budget) {
      selected.push(item.product);
      usedCategories.add(cat);
      runningTotal += Number(item.product.price);
    }
    if (selected.length >= 5) break;
  }

  const alternatives = scored
    .filter((s) => !selected.some((sel) => sel.id === s.product.id))
    .slice(0, 3)
    .map((s) => s.product);

  return {
    source: "rule_based",
    summary: `Curated ${selected.length} in-stock gaming components for ${games || "competitive"} on ${platform || "PC"} within your ₹${budget.toLocaleString("en-IN")} budget.`,
    total_price: runningTotal,
    recommendations: selected.map((p) => ({
      product_id: p.id,
      name: p.name,
      price: Number(p.price),
      category: p.category?.name ?? "Gaming Gear",
      image_url: p.images?.[0]?.image_url ?? null,
      reason: `${p.brand?.name ?? "Pro"} ${p.category?.name ?? "gear"} rated ${p.rating}★ — fits your ${performance || "target"} performance profile.`,
    })),
    alternatives: alternatives.map((p) => ({
      product_id: p.id,
      name: p.name,
      price: Number(p.price),
      category: p.category?.name ?? "Gaming Gear",
      image_url: p.images?.[0]?.image_url ?? null,
    })),
  };
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json();
    const budget = Number(body.budget ?? 50000);
    const games = String(body.games ?? "Competitive FPS");
    const platform = String(body.platform ?? "PC");
    const equipment: string[] = Array.isArray(body.equipment) ? body.equipment : ["mouse", "keyboard", "headset", "monitor"];
    const performance = String(body.performance ?? "Competitive");
    const prompt = String(body.prompt ?? "");

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, serviceRoleKey);

    const { data: products, error } = await supabase
      .from("products")
      .select(`
        id, name, slug, price, rating, stock_quantity, description,
        category:categories(name, slug),
        brand:brands(name),
        images:product_images(image_url)
      `)
      .eq("is_active", true)
      .gt("stock_quantity", 0);

    if (error || !products) {
      throw new Error(error?.message ?? "Failed to query products");
    }

    const catalogue = products as unknown as CatalogueProduct[];
    const fallback = ruleBasedRecommend(catalogue, budget, games, platform, equipment, performance);

    const geminiApiKey = Deno.env.get("GEMINI_API_KEY");
    if (!geminiApiKey) {
      return new Response(JSON.stringify(fallback), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const compactCatalogue = catalogue.map((p) => ({
      id: p.id,
      name: p.name,
      price: Number(p.price),
      category: p.category?.name,
      brand: p.brand?.name,
      rating: p.rating,
    }));

    const aiPrompt = `You are NEXORA GAMING's AI Gear Recommender.
User profile: budget=₹${budget}, games="${games}", platform="${platform}", equipment=${JSON.stringify(equipment)}, performance="${performance}", extra="${prompt}".
Real catalogue (ONLY pick product_id values from this list, stay <= budget):
${JSON.stringify(compactCatalogue)}
Return strict JSON with keys: summary (string), recommendations (array of {product_id, reason}), alternatives (array of {product_id}).`;

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${geminiApiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: aiPrompt }] }],
          generationConfig: { responseMimeType: "application/json" },
        }),
      },
    );

    if (!geminiRes.ok) {
      return new Response(JSON.stringify(fallback), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const geminiJson = await geminiRes.json();
    const text = geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) {
      return new Response(JSON.stringify(fallback), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const parsed = JSON.parse(text);
    const byId = new Map(catalogue.map((p) => [p.id, p]));
    const recs = (parsed.recommendations ?? [])
      .map((r: { product_id: string; reason: string }) => {
        const p = byId.get(r.product_id);
        if (!p) return null;
        return {
          product_id: p.id,
          name: p.name,
          price: Number(p.price),
          category: p.category?.name ?? "Gaming Gear",
          image_url: p.images?.[0]?.image_url ?? null,
          reason: r.reason,
        };
      })
      .filter(Boolean);

    if (recs.length === 0) {
      return new Response(JSON.stringify(fallback), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const totalPrice = recs.reduce((acc: number, item: { price: number }) => acc + item.price, 0);
    const alts = (parsed.alternatives ?? [])
      .map((a: { product_id: string }) => byId.get(a.product_id))
      .filter(Boolean)
      .map((p: CatalogueProduct) => ({
        product_id: p.id,
        name: p.name,
        price: Number(p.price),
        category: p.category?.name ?? "Gaming Gear",
        image_url: p.images?.[0]?.image_url ?? null,
      }));

    return new Response(
      JSON.stringify({
        source: "gemini",
        summary: parsed.summary ?? fallback.summary,
        total_price: totalPrice,
        recommendations: recs,
        alternatives: alts.length > 0 ? alts : fallback.alternatives,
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
