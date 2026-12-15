-- NEXORA GAMING: 003_functions_triggers_realtime.sql
-- Transaction-safe order creation, XP rewards, rating sync, stock triggers, and Realtime

-- ============================================================================
-- 1. AUTOMATIC PROFILE, CART & WISHLIST PROVISIONING ON SIGNUP
-- ============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, email, avatar_url)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', split_part(NEW.email, '@', 1)),
    NEW.email,
    NEW.raw_user_meta_data ->> 'avatar_url'
  )
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.carts (user_id) VALUES (NEW.id) ON CONFLICT (user_id) DO NOTHING;
  INSERT INTO public.wishlists (user_id) VALUES (NEW.id) ON CONFLICT (user_id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================================
-- 2. GAMER LEVEL & SERVER-SIDE XP AWARDING
-- ============================================================================

CREATE OR REPLACE FUNCTION public.compute_gamer_level(p_xp INTEGER)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
  IF p_xp >= 10000 THEN
    RETURN 'Legend';
  ELSIF p_xp >= 4000 THEN
    RETURN 'Elite Gamer';
  ELSIF p_xp >= 1200 THEN
    RETURN 'Pro Gamer';
  ELSE
    RETURN 'Rookie';
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.award_xp(
  p_user_id UUID,
  p_xp_amount INTEGER,
  p_type TEXT,
  p_description TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_new_xp INTEGER;
  v_new_level TEXT;
BEGIN
  IF p_xp_amount <= 0 THEN
    RETURN;
  END IF;

  INSERT INTO public.loyalty_transactions (user_id, xp_amount, transaction_type, description)
  VALUES (p_user_id, p_xp_amount, p_type, p_description);

  UPDATE public.profiles
  SET xp_points = xp_points + p_xp_amount,
      gamer_level = public.compute_gamer_level(xp_points + p_xp_amount),
      updated_at = NOW()
  WHERE id = p_user_id
  RETURNING xp_points, gamer_level INTO v_new_xp, v_new_level;

  IF v_new_xp >= 100 THEN
    INSERT INTO public.gamer_achievements (user_id, achievement_name, achievement_description)
    VALUES (p_user_id, 'First Blood', 'Earned your first 100 Nexora XP')
    ON CONFLICT (user_id, achievement_name) DO NOTHING;
  END IF;

  IF v_new_xp >= 1200 THEN
    INSERT INTO public.gamer_achievements (user_id, achievement_name, achievement_description)
    VALUES (p_user_id, 'Pro Loadout', 'Reached Pro Gamer rank (1,200+ XP)')
    ON CONFLICT (user_id, achievement_name) DO NOTHING;
  END IF;

  IF v_new_xp >= 4000 THEN
    INSERT INTO public.gamer_achievements (user_id, achievement_name, achievement_description)
    VALUES (p_user_id, 'Apex Predator', 'Reached Elite Gamer rank (4,000+ XP)')
    ON CONFLICT (user_id, achievement_name) DO NOTHING;
  END IF;

  INSERT INTO public.notifications (user_id, title, message, type)
  VALUES (
    p_user_id,
    '+' || p_xp_amount || ' XP Unlocked!',
    p_description || ' (Rank: ' || COALESCE(v_new_level, 'Rookie') || ')',
    'reward'
  );
END;
$$;

-- ============================================================================
-- 3. TRANSACTION-SAFE ORDER CREATION RPC
-- ============================================================================

CREATE OR REPLACE FUNCTION public.create_checkout_order(
  p_address_id UUID,
  p_payment_method TEXT DEFAULT 'razorpay',
  p_coupon_code TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_cart_id UUID;
  v_subtotal NUMERIC(12, 2) := 0;
  v_discount NUMERIC(12, 2) := 0;
  v_delivery NUMERIC(12, 2) := 0;
  v_total NUMERIC(12, 2) := 0;
  v_coupon public.coupons%ROWTYPE;
  v_order_id UUID;
  v_order_number TEXT;
  v_item RECORD;
  v_unit_price NUMERIC(12, 2);
  v_item_count INTEGER := 0;
  v_xp_earned INTEGER := 0;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF p_payment_method NOT IN ('razorpay', 'cod') THEN
    RAISE EXCEPTION 'Unsupported payment method';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.user_addresses
    WHERE id = p_address_id AND user_id = v_user_id
  ) THEN
    RAISE EXCEPTION 'Invalid delivery address';
  END IF;

  SELECT id INTO v_cart_id FROM public.carts WHERE user_id = v_user_id;
  IF v_cart_id IS NULL THEN
    RAISE EXCEPTION 'Cart not found';
  END IF;

  -- Lock products & variants in deterministic order to prevent overselling
  FOR v_item IN
    SELECT
      ci.id AS cart_item_id,
      ci.quantity,
      ci.variant_id,
      p.id AS product_id,
      p.name AS product_name,
      p.price,
      p.stock_quantity AS product_stock,
      p.is_active,
      pv.variant_name,
      pv.variant_value,
      pv.additional_price,
      pv.stock_quantity AS variant_stock
    FROM public.cart_items ci
    JOIN public.products p ON p.id = ci.product_id
    LEFT JOIN public.product_variants pv ON pv.id = ci.variant_id
    WHERE ci.cart_id = v_cart_id
    ORDER BY p.id
    FOR UPDATE OF p
  LOOP
    IF NOT v_item.is_active THEN
      RAISE EXCEPTION 'Product % is no longer available', v_item.product_name;
    END IF;

    IF v_item.variant_id IS NOT NULL THEN
      IF v_item.variant_stock < v_item.quantity THEN
        RAISE EXCEPTION 'Insufficient variant stock for %', v_item.product_name;
      END IF;
    ELSE
      IF v_item.product_stock < v_item.quantity THEN
        RAISE EXCEPTION 'Insufficient stock for %', v_item.product_name;
      END IF;
    END IF;

    v_unit_price := v_item.price + COALESCE(v_item.additional_price, 0);
    v_subtotal := v_subtotal + (v_unit_price * v_item.quantity);
    v_item_count := v_item_count + 1;
  END LOOP;

  IF v_item_count = 0 THEN
    RAISE EXCEPTION 'Your cart is empty';
  END IF;

  -- Coupon validation
  IF p_coupon_code IS NOT NULL AND btrim(p_coupon_code) <> '' THEN
    SELECT * INTO v_coupon
    FROM public.coupons
    WHERE upper(code) = upper(btrim(p_coupon_code))
      AND is_active = TRUE
      AND expiry_date > NOW()
    FOR UPDATE;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Invalid or expired coupon code';
    END IF;

    IF v_coupon.usage_limit IS NOT NULL AND v_coupon.used_count >= v_coupon.usage_limit THEN
      RAISE EXCEPTION 'Coupon usage limit reached';
    END IF;

    IF v_subtotal < v_coupon.minimum_order_amount THEN
      RAISE EXCEPTION 'Minimum order of ₹% required for coupon %', v_coupon.minimum_order_amount, v_coupon.code;
    END IF;

    IF v_coupon.discount_type = 'percentage' THEN
      v_discount := ROUND((v_subtotal * v_coupon.discount_value) / 100.0, 2);
      IF v_coupon.maximum_discount IS NOT NULL AND v_discount > v_coupon.maximum_discount THEN
        v_discount := v_coupon.maximum_discount;
      END IF;
    ELSE
      v_discount := LEAST(v_coupon.discount_value, v_subtotal);
    END IF;

    UPDATE public.coupons SET used_count = used_count + 1 WHERE id = v_coupon.id;
  END IF;

  -- Free delivery above ₹2,999
  IF (v_subtotal - v_discount) < 2999 THEN
    v_delivery := 149.00;
  END IF;

  v_total := GREATEST(0, v_subtotal - v_discount + v_delivery);
  v_order_number := 'NXG-' || to_char(NOW(), 'YYYYMMDD') || '-' || upper(substr(gen_random_uuid()::text, 1, 6));

  INSERT INTO public.orders (
    user_id, order_number, address_id, coupon_code,
    subtotal, discount, delivery_charge, total_amount,
    payment_method, payment_status, order_status
  )
  VALUES (
    v_user_id, v_order_number, p_address_id, NULLIF(upper(btrim(COALESCE(p_coupon_code, ''))), ''),
    v_subtotal, v_discount, v_delivery, v_total,
    p_payment_method,
    CASE WHEN p_payment_method = 'cod' THEN 'cod_pending' ELSE 'pending' END,
    CASE WHEN p_payment_method = 'cod' THEN 'confirmed' ELSE 'order_placed' END
  )
  RETURNING id INTO v_order_id;

  -- Create order items & deduct stock
  FOR v_item IN
    SELECT
      ci.quantity,
      ci.variant_id,
      p.id AS product_id,
      p.name AS product_name,
      p.price,
      pv.variant_name,
      pv.variant_value,
      pv.additional_price
    FROM public.cart_items ci
    JOIN public.products p ON p.id = ci.product_id
    LEFT JOIN public.product_variants pv ON pv.id = ci.variant_id
    WHERE ci.cart_id = v_cart_id
  LOOP
    v_unit_price := v_item.price + COALESCE(v_item.additional_price, 0);

    INSERT INTO public.order_items (
      order_id, product_id, product_name, quantity, unit_price, variant_details
    )
    VALUES (
      v_order_id,
      v_item.product_id,
      v_item.product_name,
      v_item.quantity,
      v_unit_price,
      CASE
        WHEN v_item.variant_id IS NOT NULL THEN jsonb_build_object(
          'variant_id', v_item.variant_id,
          'name', v_item.variant_name,
          'value', v_item.variant_value
        )
        ELSE NULL
      END
    );

    UPDATE public.products
    SET stock_quantity = GREATEST(0, stock_quantity - v_item.quantity),
        updated_at = NOW()
    WHERE id = v_item.product_id;

    IF v_item.variant_id IS NOT NULL THEN
      UPDATE public.product_variants
      SET stock_quantity = GREATEST(0, stock_quantity - v_item.quantity)
      WHERE id = v_item.variant_id;
    END IF;

    INSERT INTO public.inventory_logs (product_id, quantity_changed, change_reason)
    VALUES (v_item.product_id, -v_item.quantity, 'Order ' || v_order_number);
  END LOOP;

  -- Initial shipment record
  INSERT INTO public.shipments (order_id, tracking_number, courier_name, estimated_delivery, shipment_status)
  VALUES (
    v_order_id,
    'TRK-' || upper(substr(gen_random_uuid()::text, 1, 8)),
    'Nexora Express',
    NOW() + INTERVAL '4 days',
    CASE WHEN p_payment_method = 'cod' THEN 'confirmed' ELSE 'order_placed' END
  );

  -- Initial payment record for COD
  IF p_payment_method = 'cod' THEN
    INSERT INTO public.payments (order_id, user_id, payment_provider, amount, payment_status)
    VALUES (v_order_id, v_user_id, 'cod', v_total, 'cod_pending');

    v_xp_earned := GREATEST(10, FLOOR(v_total / 100)::INTEGER);
    PERFORM public.award_xp(v_user_id, v_xp_earned, 'purchase', 'Order ' || v_order_number || ' placed');
  END IF;

  INSERT INTO public.notifications (user_id, title, message, type)
  VALUES (
    v_user_id,
    'Order ' || v_order_number || ' Placed',
    'Your Nexora Gaming gear order of ₹' || v_total || ' is being prepared.',
    'order'
  );

  -- Clear cart
  DELETE FROM public.cart_items WHERE cart_id = v_cart_id;

  RETURN jsonb_build_object(
    'order_id', v_order_id,
    'order_number', v_order_number,
    'subtotal', v_subtotal,
    'discount', v_discount,
    'delivery_charge', v_delivery,
    'total_amount', v_total,
    'payment_method', p_payment_method
  );
END;
$$;

-- ============================================================================
-- 4. SYNC PRODUCT RATING & AWARD REVIEW XP
-- ============================================================================

CREATE OR REPLACE FUNCTION public.on_review_changed()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_target_product_id UUID := COALESCE(NEW.product_id, OLD.product_id);
BEGIN
  UPDATE public.products
  SET rating = COALESCE((
    SELECT ROUND(AVG(rating)::numeric, 2)
    FROM public.product_reviews
    WHERE product_id = v_target_product_id
  ), 0.00),
  updated_at = NOW()
  WHERE id = v_target_product_id;

  IF TG_OP = 'INSERT' THEN
    PERFORM public.award_xp(NEW.user_id, 75, 'review', 'Verified product review submitted');
  END IF;

  RETURN COALESCE(NEW, OLD);
END;
$$;

DROP TRIGGER IF EXISTS trg_review_changed ON public.product_reviews;
CREATE TRIGGER trg_review_changed
  AFTER INSERT OR UPDATE OR DELETE ON public.product_reviews
  FOR EACH ROW EXECUTE FUNCTION public.on_review_changed();

-- ============================================================================
-- 5. CANCEL ORDER (CUSTOMER-SAFE RPC)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.cancel_customer_order(p_order_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_order public.orders%ROWTYPE;
  v_item RECORD;
BEGIN
  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id AND user_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Order not found';
  END IF;

  IF v_order.order_status NOT IN ('order_placed', 'confirmed', 'packed') THEN
    RAISE EXCEPTION 'Order cannot be cancelled after shipping';
  END IF;

  UPDATE public.orders
  SET order_status = 'cancelled',
      payment_status = CASE WHEN payment_status = 'paid' THEN 'refunded' ELSE payment_status END,
      updated_at = NOW()
  WHERE id = p_order_id;

  UPDATE public.shipments
  SET shipment_status = 'cancelled', updated_at = NOW()
  WHERE order_id = p_order_id;

  FOR v_item IN SELECT product_id, quantity FROM public.order_items WHERE order_id = p_order_id
  LOOP
    UPDATE public.products
    SET stock_quantity = stock_quantity + v_item.quantity, updated_at = NOW()
    WHERE id = v_item.product_id;

    INSERT INTO public.inventory_logs (product_id, quantity_changed, change_reason)
    VALUES (v_item.product_id, v_item.quantity, 'Cancelled order ' || v_order.order_number);
  END LOOP;

  INSERT INTO public.notifications (user_id, title, message, type)
  VALUES (
    auth.uid(),
    'Order ' || v_order.order_number || ' Cancelled',
    'Your order has been cancelled and stock restored.',
    'order'
  );
END;
$$;

-- ============================================================================
-- 6. BACK-IN-STOCK NOTIFICATION TRIGGER
-- ============================================================================

CREATE OR REPLACE FUNCTION public.notify_stock_alerts()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_alert RECORD;
BEGIN
  IF OLD.stock_quantity = 0 AND NEW.stock_quantity > 0 THEN
    FOR v_alert IN
      SELECT id, user_id FROM public.stock_alerts
      WHERE product_id = NEW.id AND is_notified = FALSE
    LOOP
      INSERT INTO public.notifications (user_id, title, message, type)
      VALUES (
        v_alert.user_id,
        'Back in Stock!',
        NEW.name || ' is now available at ₹' || NEW.price || '.',
        'back_in_stock'
      );

      UPDATE public.stock_alerts SET is_notified = TRUE WHERE id = v_alert.id;
    END LOOP;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_notify_stock_alerts ON public.products;
CREATE TRIGGER trg_notify_stock_alerts
  AFTER UPDATE OF stock_quantity ON public.products
  FOR EACH ROW EXECUTE FUNCTION public.notify_stock_alerts();

-- ============================================================================
-- 7. REALTIME PUBLICATION
-- ============================================================================

ALTER PUBLICATION supabase_realtime ADD TABLE public.products;
ALTER PUBLICATION supabase_realtime ADD TABLE public.orders;
ALTER PUBLICATION supabase_realtime ADD TABLE public.shipments;
ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE public.support_tickets;

-- Restrict SECURITY DEFINER function execution privileges
REVOKE ALL ON FUNCTION public.award_xp(UUID, INTEGER, TEXT, TEXT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.award_xp(UUID, INTEGER, TEXT, TEXT) TO service_role;

REVOKE ALL ON FUNCTION public.create_checkout_order(UUID, TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_checkout_order(UUID, TEXT, TEXT) TO authenticated;

REVOKE ALL ON FUNCTION public.cancel_customer_order(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cancel_customer_order(UUID) TO authenticated;

CREATE OR REPLACE FUNCTION public.compute_gamer_level(p_xp INTEGER)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
SET search_path = public
AS $$
BEGIN
  IF p_xp >= 10000 THEN
    RETURN 'Legend';
  ELSIF p_xp >= 4000 THEN
    RETURN 'Elite Gamer';
  ELSIF p_xp >= 1200 THEN
    RETURN 'Pro Gamer';
  ELSE
    RETURN 'Rookie';
  END IF;
END;
$$;
