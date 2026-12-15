# NEXORA GAMING — Monorepo

**"LEVEL UP YOUR GAME."**

Complete gaming hardware e-commerce ecosystem built with Flutter, Next.js (TypeScript + Tailwind CSS), and Supabase.

## Structure

```text
nexora_gaming/
├── mobile_app/          # Flutter mobile app (nexora_gaming_app / com.nexoragaming.app)
├── web/                 # Next.js responsive storefront (nexora_gaming_web)
├── admin/               # Next.js responsive admin dashboard (nexora_gaming_admin)
└── backend/
    └── supabase/
        ├── config.toml
        ├── migrations/
        │   ├── 001_initial_schema.sql
        │   ├── 002_rls_policies.sql
        │   ├── 003_functions_triggers_realtime.sql
        │   └── 004_storage_buckets.sql
        ├── seed.sql
        └── functions/
            ├── verify-razorpay-payment/
            ├── create-razorpay-order/
            └── ai-gear-recommender/
```

## Quick Start

1. **Supabase**: Run the SQL files in `backend/supabase/migrations/` in numeric order (`001` → `004`), then run `backend/supabase/seed.sql`. Deploy the Edge Functions in `backend/supabase/functions/`. See [backend/supabase/README.md](backend/supabase/README.md).
2. **Website (`web/`)**:
   ```bash
   cd web
   cp .env.example .env.local
   npm install
   npm run dev
   ```
3. **Admin Dashboard (`admin/`)**:
   ```bash
   cd admin
   cp .env.example .env.local
   npm install
   npm run dev -- -p 3001
   ```
4. **Flutter Mobile App (`mobile_app/`)**:
   ```bash
   cd mobile_app
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... --dart-define=RAZORPAY_KEY_ID=...
   ```
