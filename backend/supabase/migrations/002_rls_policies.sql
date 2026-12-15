-- NEXORA GAMING: 002_rls_policies.sql
-- Row-Level Security across all 34 tables with initPlan (select auth.uid()) optimization

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = (SELECT auth.uid())
      AND role IN ('admin', 'moderator')
  );
$$;

-- Protect privileged profile columns from non-admin modification
CREATE OR REPLACE FUNCTION public.guard_profile_privileged_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF (NEW.role IS DISTINCT FROM OLD.role OR NEW.xp_points IS DISTINCT FROM OLD.xp_points OR NEW.gamer_level IS DISTINCT FROM OLD.gamer_level)
     AND NOT public.is_admin()
     AND current_user NOT IN ('postgres', 'supabase_admin', 'service_role') THEN
    RAISE EXCEPTION 'Only administrators or server processes can modify role, XP, or gamer_level';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_guard_profile_privileged ON public.profiles;
CREATE TRIGGER trg_guard_profile_privileged
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.guard_profile_privileged_columns();

-- Enable RLS on every table
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_specifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wishlist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coupons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.flash_sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_bundles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bundle_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_comparisons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_views ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gaming_setups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gaming_setup_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gamer_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.support_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.return_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.setup_gallery_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- PROFILES & ADDRESSES
-- ============================================================================

CREATE POLICY "Profiles: users read own or admin reads all"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Profiles: users update own or admin updates"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (id = (SELECT auth.uid()) OR public.is_admin())
  WITH CHECK (id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Addresses: own CRUD or admin read"
  ON public.user_addresses FOR ALL
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin())
  WITH CHECK (user_id = (SELECT auth.uid()) OR public.is_admin());

-- ============================================================================
-- CATALOGUE (Public read active; Admin write)
-- ============================================================================

CREATE POLICY "Categories: public read active or admin all"
  ON public.categories FOR SELECT
  USING (is_active = TRUE OR public.is_admin());

CREATE POLICY "Categories: admin write"
  ON public.categories FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Brands: public read"
  ON public.brands FOR SELECT
  USING (TRUE);

CREATE POLICY "Brands: admin write"
  ON public.brands FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Products: public read active or admin all"
  ON public.products FOR SELECT
  USING (is_active = TRUE OR public.is_admin());

CREATE POLICY "Products: admin write"
  ON public.products FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Product images: public read active product or admin"
  ON public.product_images FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_id AND (p.is_active = TRUE OR public.is_admin()))
  );

CREATE POLICY "Product images: admin write"
  ON public.product_images FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Product variants: public read"
  ON public.product_variants FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_id AND (p.is_active = TRUE OR public.is_admin()))
  );

CREATE POLICY "Product variants: admin write"
  ON public.product_variants FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Product specs: public read"
  ON public.product_specifications FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_id AND (p.is_active = TRUE OR public.is_admin()))
  );

CREATE POLICY "Product specs: admin write"
  ON public.product_specifications FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Inventory logs: admin only"
  ON public.inventory_logs FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- ============================================================================
-- CARTS & WISHLISTS
-- ============================================================================

CREATE POLICY "Carts: own access"
  ON public.carts FOR ALL
  TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Cart items: own access"
  ON public.cart_items FOR ALL
  TO authenticated
  USING (EXISTS (SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())))
  WITH CHECK (EXISTS (SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())));

CREATE POLICY "Wishlists: own access"
  ON public.wishlists FOR ALL
  TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Wishlist items: own access"
  ON public.wishlist_items FOR ALL
  TO authenticated
  USING (EXISTS (SELECT 1 FROM public.wishlists w WHERE w.id = wishlist_id AND w.user_id = (SELECT auth.uid())))
  WITH CHECK (EXISTS (SELECT 1 FROM public.wishlists w WHERE w.id = wishlist_id AND w.user_id = (SELECT auth.uid())));

-- ============================================================================
-- ORDERS, PAYMENTS & SHIPMENTS
-- ============================================================================

CREATE POLICY "Orders: own read or admin all"
  ON public.orders FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Orders: admin update"
  ON public.orders FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Order items: own read or admin all"
  ON public.order_items FOR SELECT
  TO authenticated
  USING (
    EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = (SELECT auth.uid()) OR public.is_admin()))
  );

CREATE POLICY "Payments: own read or admin all"
  ON public.payments FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Shipments: own read or admin all"
  ON public.shipments FOR SELECT
  TO authenticated
  USING (
    EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = (SELECT auth.uid()) OR public.is_admin()))
  );

CREATE POLICY "Shipments: admin write"
  ON public.shipments FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- ============================================================================
-- PROMOTIONS
-- ============================================================================

CREATE POLICY "Coupons: authenticated read active or admin all"
  ON public.coupons FOR SELECT
  TO authenticated
  USING ((is_active = TRUE AND expiry_date > NOW()) OR public.is_admin());

CREATE POLICY "Coupons: admin write"
  ON public.coupons FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Flash sales: public read active or admin"
  ON public.flash_sales FOR SELECT
  USING (is_active = TRUE OR public.is_admin());

CREATE POLICY "Flash sales: admin write"
  ON public.flash_sales FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Bundles: public read active or admin"
  ON public.product_bundles FOR SELECT
  USING (is_active = TRUE OR public.is_admin());

CREATE POLICY "Bundles: admin write"
  ON public.product_bundles FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Bundle items: public read"
  ON public.bundle_items FOR SELECT
  USING (TRUE);

CREATE POLICY "Bundle items: admin write"
  ON public.bundle_items FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- ============================================================================
-- REVIEWS, COMPARISONS, VIEWS, NOTIFICATIONS
-- ============================================================================

CREATE POLICY "Reviews: public read"
  ON public.product_reviews FOR SELECT
  USING (TRUE);

CREATE POLICY "Reviews: verified buyers insert own"
  ON public.product_reviews FOR INSERT
  TO authenticated
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.orders o
      JOIN public.order_items oi ON oi.order_id = o.id
      WHERE o.id = order_id
        AND o.user_id = (SELECT auth.uid())
        AND oi.product_id = product_id
        AND o.order_status IN ('delivered', 'confirmed', 'packed', 'shipped', 'out_for_delivery', 'order_placed')
    )
  );

CREATE POLICY "Reviews: own delete or admin manage"
  ON public.product_reviews FOR DELETE
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Comparisons: own CRUD"
  ON public.product_comparisons FOR ALL
  TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Product views: insert own or anon"
  ON public.product_views FOR INSERT
  WITH CHECK (user_id IS NULL OR user_id = (SELECT auth.uid()));

CREATE POLICY "Product views: own or admin read"
  ON public.product_views FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Notifications: own read or admin"
  ON public.notifications FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Notifications: own mark read"
  ON public.notifications FOR UPDATE
  TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Notifications: admin insert"
  ON public.notifications FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin());

-- ============================================================================
-- GAMING SETUPS, LOYALTY, ALERTS, SUPPORT, RETURNS, REPORTS, AUDIT
-- ============================================================================

CREATE POLICY "Gaming setups: public read approved/public or own or admin"
  ON public.gaming_setups FOR SELECT
  USING (visibility IN ('public', 'approved') OR user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Gaming setups: own insert"
  ON public.gaming_setups FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Gaming setups: own update or admin"
  ON public.gaming_setups FOR UPDATE
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin())
  WITH CHECK (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Gaming setups: own delete or admin"
  ON public.gaming_setups FOR DELETE
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Gaming setup items: read if setup readable"
  ON public.gaming_setup_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.gaming_setups gs
      WHERE gs.id = setup_id
        AND (gs.visibility IN ('public', 'approved') OR gs.user_id = (SELECT auth.uid()) OR public.is_admin())
    )
  );

CREATE POLICY "Gaming setup items: own setup write"
  ON public.gaming_setup_items FOR ALL
  TO authenticated
  USING (
    EXISTS (SELECT 1 FROM public.gaming_setups gs WHERE gs.id = setup_id AND (gs.user_id = (SELECT auth.uid()) OR public.is_admin()))
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.gaming_setups gs WHERE gs.id = setup_id AND (gs.user_id = (SELECT auth.uid()) OR public.is_admin()))
  );

CREATE POLICY "Loyalty transactions: own read or admin"
  ON public.loyalty_transactions FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Gamer achievements: own read or admin"
  ON public.gamer_achievements FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Stock alerts: own CRUD"
  ON public.stock_alerts FOR ALL
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin())
  WITH CHECK (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Support tickets: own read or admin all"
  ON public.support_tickets FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Support tickets: own create"
  ON public.support_tickets FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Support tickets: admin update"
  ON public.support_tickets FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Return requests: own read or admin all"
  ON public.return_requests FOR SELECT
  TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Return requests: own create for own order"
  ON public.return_requests FOR INSERT
  TO authenticated
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND o.user_id = (SELECT auth.uid()))
  );

CREATE POLICY "Return requests: admin update"
  ON public.return_requests FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Setup reports: own insert"
  ON public.setup_gallery_reports FOR INSERT
  TO authenticated
  WITH CHECK (reporter_id = (SELECT auth.uid()));

CREATE POLICY "Setup reports: own read or admin all"
  ON public.setup_gallery_reports FOR SELECT
  TO authenticated
  USING (reporter_id = (SELECT auth.uid()) OR public.is_admin());

CREATE POLICY "Setup reports: admin update"
  ON public.setup_gallery_reports FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Audit logs: admin only"
  ON public.audit_logs FOR ALL
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
