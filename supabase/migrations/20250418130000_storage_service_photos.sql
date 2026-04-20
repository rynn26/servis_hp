-- Bucket foto service (dokumentasi masuk / selesai)
INSERT INTO storage.buckets (id, name, public)
VALUES ('service-photos', 'service-photos', true)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

DROP POLICY IF EXISTS "service_photos_select_auth" ON storage.objects;
CREATE POLICY "service_photos_select_auth"
  ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'service-photos');

DROP POLICY IF EXISTS "service_photos_insert_auth" ON storage.objects;
CREATE POLICY "service_photos_insert_auth"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'service-photos');

DROP POLICY IF EXISTS "service_photos_update_auth" ON storage.objects;
CREATE POLICY "service_photos_update_auth"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'service-photos');

DROP POLICY IF EXISTS "service_photos_delete_admin" ON storage.objects;
CREATE POLICY "service_photos_delete_admin"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'service-photos' AND public.is_admin_or_owner());
