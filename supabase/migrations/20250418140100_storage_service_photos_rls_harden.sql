-- Perketat Storage bucket service-photos (peringatan Supabase: SELECT terlalu luas = semua file bisa di-list).
-- Jalankan setelah 20250418130000_storage_service_photos.sql
--
-- Perubahan:
-- 1) Bucket privat (tidak ada akses anonim lewat URL publik).
-- 2) SELECT: hanya staff, dan path harus diawali UUID tiket yang ada di public.service_orders (folder pertama = order id).
-- 3) INSERT: sama — tidak bisa upload ke "folder" order fiktif.
-- 4) UPDATE: hanya admin/owner (sejajar dengan DELETE).

UPDATE storage.buckets
SET public = false
WHERE id = 'service-photos';

DROP POLICY IF EXISTS "service_photos_select_auth" ON storage.objects;

CREATE POLICY "service_photos_select_staff_order_path"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'service-photos'
    AND public.is_staff()
    AND EXISTS (
      SELECT 1
      FROM public.service_orders o
      WHERE o.id::text = split_part(name, '/', 1)
    )
  );

DROP POLICY IF EXISTS "service_photos_insert_auth" ON storage.objects;

CREATE POLICY "service_photos_insert_staff_order_path"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'service-photos'
    AND public.is_staff()
    AND EXISTS (
      SELECT 1
      FROM public.service_orders o
      WHERE o.id::text = split_part(name, '/', 1)
    )
  );

DROP POLICY IF EXISTS "service_photos_update_auth" ON storage.objects;

CREATE POLICY "service_photos_update_admin"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'service-photos' AND public.is_admin_or_owner())
  WITH CHECK (bucket_id = 'service-photos' AND public.is_admin_or_owner());
