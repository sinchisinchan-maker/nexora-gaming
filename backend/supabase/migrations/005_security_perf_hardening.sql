-- NEXORA GAMING: 005_security_perf_hardening.sql
-- Revoke direct RPC execution on internal trigger functions & split admin write policies

REVOKE ALL ON FUNCTION public.guard_profile_privileged_columns() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.notify_stock_alerts() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.on_review_changed() FROM PUBLIC, anon, authenticated;

DROP POLICY IF EXISTS "Categories: admin write" ON public.categories;
CREATE POLICY "Categories: admin insert" ON public.categories FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Categories: admin update" ON public.categories FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Categories: admin delete" ON public.categories FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Brands: admin write" ON public.brands;
CREATE POLICY "Brands: admin insert" ON public.brands FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Brands: admin update" ON public.brands FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Brands: admin delete" ON public.brands FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Products: admin write" ON public.products;
CREATE POLICY "Products: admin insert" ON public.products FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Products: admin update" ON public.products FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Products: admin delete" ON public.products FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Product images: admin write" ON public.product_images;
CREATE POLICY "Product images: admin insert" ON public.product_images FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Product images: admin update" ON public.product_images FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Product images: admin delete" ON public.product_images FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Product variants: admin write" ON public.product_variants;
CREATE POLICY "Product variants: admin insert" ON public.product_variants FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Product variants: admin update" ON public.product_variants FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Product variants: admin delete" ON public.product_variants FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Product specs: admin write" ON public.product_specifications;
CREATE POLICY "Product specs: admin insert" ON public.product_specifications FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Product specs: admin update" ON public.product_specifications FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Product specs: admin delete" ON public.product_specifications FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Shipments: admin write" ON public.shipments;
CREATE POLICY "Shipments: admin insert" ON public.shipments FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Shipments: admin update" ON public.shipments FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Shipments: admin delete" ON public.shipments FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Coupons: admin write" ON public.coupons;
CREATE POLICY "Coupons: admin insert" ON public.coupons FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Coupons: admin update" ON public.coupons FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Coupons: admin delete" ON public.coupons FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Flash sales: admin write" ON public.flash_sales;
CREATE POLICY "Flash sales: admin insert" ON public.flash_sales FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Flash sales: admin update" ON public.flash_sales FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Flash sales: admin delete" ON public.flash_sales FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Bundles: admin write" ON public.product_bundles;
CREATE POLICY "Bundles: admin insert" ON public.product_bundles FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Bundles: admin update" ON public.product_bundles FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Bundles: admin delete" ON public.product_bundles FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Bundle items: admin write" ON public.bundle_items;
CREATE POLICY "Bundle items: admin insert" ON public.bundle_items FOR INSERT TO authenticated WITH CHECK (public.is_admin());
CREATE POLICY "Bundle items: admin update" ON public.bundle_items FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Bundle items: admin delete" ON public.bundle_items FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Gaming setup items: own setup write" ON public.gaming_setup_items;
CREATE POLICY "Gaming setup items: own setup insert" ON public.gaming_setup_items FOR INSERT TO authenticated
  WITH CHECK (EXISTS (SELECT 1 FROM public.gaming_setups gs WHERE gs.id = setup_id AND (gs.user_id = (SELECT auth.uid()) OR public.is_admin())));
CREATE POLICY "Gaming setup items: own setup update" ON public.gaming_setup_items FOR UPDATE TO authenticated
  USING (EXISTS (SELECT 1 FROM public.gaming_setups gs WHERE gs.id = setup_id AND (gs.user_id = (SELECT auth.uid()) OR public.is_admin())))
  WITH CHECK (EXISTS (SELECT 1 FROM public.gaming_setups gs WHERE gs.id = setup_id AND (gs.user_id = (SELECT auth.uid()) OR public.is_admin())));
CREATE POLICY "Gaming setup items: own setup delete" ON public.gaming_setup_items FOR DELETE TO authenticated
  USING (EXISTS (SELECT 1 FROM public.gaming_setups gs WHERE gs.id = setup_id AND (gs.user_id = (SELECT auth.uid()) OR public.is_admin())));
