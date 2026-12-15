# NEXORA GAMING — Supabase Backend

## Deployment Instructions

Because no Supabase MCP project is connected in the local CLI environment, apply the SQL migrations and Edge Functions to your Supabase project using either the Supabase Dashboard SQL Editor or the Supabase CLI:

### Option A: Supabase CLI
```bash
supabase login
supabase link --project-ref <YOUR_PROJECT_REF>
supabase db push
psql "$SUPABASE_DB_URL" -f backend/supabase/seed.sql

# Set Edge Function secrets (NEVER expose these to client apps)
supabase secrets set RAZORPAY_KEY_ID=rzp_test_...
supabase secrets set RAZORPAY_KEY_SECRET=...
supabase secrets set GEMINI_API_KEY=...

# Deploy Edge Functions
supabase functions deploy create-razorpay-order
supabase functions deploy verify-razorpay-payment
supabase functions deploy ai-gear-recommender
```

### Option B: Supabase Dashboard SQL Editor
Run the files in exact numeric order:
1. `migrations/001_initial_schema.sql` (34 tables, indexes, constraints)
2. `migrations/002_rls_policies.sql` (RLS enabled + `is_admin()` helper + policies)
3. `migrations/003_functions_triggers_realtime.sql` (order RPC, XP engine, rating sync, stock alerts, Realtime)
4. `migrations/004_storage_buckets.sql` (4 buckets + upload policies)
5. `seed.sql` (categories, brands, 18 products, variants, specs, coupons, flash sales, bundles)

### Promoting an Admin Account
After registering a user via Auth, promote them in SQL:
```sql
UPDATE public.profiles SET role = 'admin' WHERE email = 'admin@nexoragaming.com';
```
