-- NEXORA GAMING: 004_storage_buckets.sql
-- Storage buckets with upload size limits, MIME validation, and access policies

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('product_images', 'product_images', TRUE, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('user_avatars', 'user_avatars', TRUE, 2097152, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('gaming_setups', 'gaming_setups', TRUE, 8388608, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('review_images', 'review_images', TRUE, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- Public read access for all 4 buckets
CREATE POLICY "Public read product_images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'product_images');

CREATE POLICY "Admin upload product_images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'product_images' AND public.is_admin());

CREATE POLICY "Admin update product_images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'product_images' AND public.is_admin());

CREATE POLICY "Admin delete product_images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'product_images' AND public.is_admin());

CREATE POLICY "Public read user_avatars"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'user_avatars');

CREATE POLICY "Users upload own avatar"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'user_avatars' AND (SELECT auth.uid())::text = (storage.foldername(name))[1]);

CREATE POLICY "Users update own avatar"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'user_avatars' AND (SELECT auth.uid())::text = (storage.foldername(name))[1]);

CREATE POLICY "Public read gaming_setups"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'gaming_setups');

CREATE POLICY "Users upload own gaming_setups"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'gaming_setups' AND (SELECT auth.uid())::text = (storage.foldername(name))[1]);

CREATE POLICY "Users update own gaming_setups"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'gaming_setups' AND (SELECT auth.uid())::text = (storage.foldername(name))[1]);

CREATE POLICY "Public read review_images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'review_images');

CREATE POLICY "Users upload own review_images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'review_images' AND (SELECT auth.uid())::text = (storage.foldername(name))[1]);
