-- Profil staff + RLS per peran. Jalankan SETELAH migrasi awal.
-- Setelah migrasi: buat user di Authentication, lalu:
-- UPDATE public.profiles SET role = 'admin' WHERE id = '<uuid user>';

CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  display_name text NOT NULL DEFAULT '',
  role text NOT NULL DEFAULT 'technician'
    CHECK (role IN ('owner', 'admin', 'technician', 'monitor'))
);

CREATE INDEX IF NOT EXISTS profiles_role_idx ON public.profiles (role);

CREATE TRIGGER profiles_set_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Isi profil saat user baru mendaftar (role default technician; set lewat metadata atau UPDATE manual)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, display_name, role)
  VALUES (
    new.id,
    COALESCE(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)),
    COALESCE(NULLIF(trim(new.raw_user_meta_data->>'role'), ''), 'technician')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN new;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created_profiles ON auth.users;
CREATE TRIGGER on_auth_user_created_profiles
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Helper: punya profil staff
CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = auth.uid());
$$;

CREATE OR REPLACE FUNCTION public.staff_role()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT p.role FROM public.profiles p WHERE p.id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION public.is_admin_or_owner()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid() AND p.role IN ('admin', 'owner')
  );
$$;

-- ---------- RLS profiles ----------
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own"
  ON public.profiles FOR SELECT TO authenticated
  USING (id = auth.uid() OR public.is_admin_or_owner());

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE TO authenticated
  USING (id = auth.uid() OR public.is_admin_or_owner())
  WITH CHECK (id = auth.uid() OR public.is_admin_or_owner());

-- ---------- Ganti policy tabel operasional ----------
DROP POLICY IF EXISTS "authenticated_full_members" ON public.members;
DROP POLICY IF EXISTS "authenticated_full_service_orders" ON public.service_orders;
DROP POLICY IF EXISTS "authenticated_read_events" ON public.service_status_events;
DROP POLICY IF EXISTS "authenticated_full_photos_meta" ON public.service_photos;
DROP POLICY IF EXISTS "authenticated_read_notifications" ON public.outbound_notifications;

-- members: semua staff baca; tulis admin/owner
DROP POLICY IF EXISTS "members_select_staff" ON public.members;
CREATE POLICY "members_select_staff"
  ON public.members FOR SELECT TO authenticated
  USING (public.is_staff());

-- Intake lapangan: admin & teknisi boleh buat/ubah data member
DROP POLICY IF EXISTS "members_write_admin" ON public.members;
CREATE POLICY "members_write_staff_intake"
  ON public.members FOR INSERT TO authenticated
  WITH CHECK (public.is_admin_or_owner() OR public.staff_role() = 'technician');

DROP POLICY IF EXISTS "members_update_admin" ON public.members;
CREATE POLICY "members_update_staff"
  ON public.members FOR UPDATE TO authenticated
  USING (public.is_admin_or_owner() OR public.staff_role() = 'technician')
  WITH CHECK (public.is_admin_or_owner() OR public.staff_role() = 'technician');

DROP POLICY IF EXISTS "members_delete_admin" ON public.members;
CREATE POLICY "members_delete_admin"
  ON public.members FOR DELETE TO authenticated
  USING (public.is_admin_or_owner());

-- service_orders: semua staff baca; insert admin/owner; update admin/owner/teknisi; hapus admin/owner
DROP POLICY IF EXISTS "orders_select_staff" ON public.service_orders;
CREATE POLICY "orders_select_staff"
  ON public.service_orders FOR SELECT TO authenticated
  USING (public.is_staff());

DROP POLICY IF EXISTS "orders_insert_admin" ON public.service_orders;
CREATE POLICY "orders_insert_staff_intake"
  ON public.service_orders FOR INSERT TO authenticated
  WITH CHECK (public.is_admin_or_owner() OR public.staff_role() = 'technician');

DROP POLICY IF EXISTS "orders_update_staff_work" ON public.service_orders;
CREATE POLICY "orders_update_staff_work"
  ON public.service_orders FOR UPDATE TO authenticated
  USING (
    public.is_admin_or_owner()
    OR public.staff_role() = 'technician'
  )
  WITH CHECK (
    public.is_admin_or_owner()
    OR public.staff_role() = 'technician'
  );

DROP POLICY IF EXISTS "orders_delete_admin" ON public.service_orders;
CREATE POLICY "orders_delete_admin"
  ON public.service_orders FOR DELETE TO authenticated
  USING (public.is_admin_or_owner());

-- events: baca staff; tulis lewat trigger / service (policy insert untuk konsistensi)
DROP POLICY IF EXISTS "events_select_staff" ON public.service_status_events;
CREATE POLICY "events_select_staff"
  ON public.service_status_events FOR SELECT TO authenticated
  USING (public.is_staff());

DROP POLICY IF EXISTS "events_insert_authenticated" ON public.service_status_events;
CREATE POLICY "events_insert_authenticated"
  ON public.service_status_events FOR INSERT TO authenticated
  WITH CHECK (public.is_staff());

-- photos: staff dengan akses order
DROP POLICY IF EXISTS "photos_all_staff" ON public.service_photos;
CREATE POLICY "photos_select_staff" ON public.service_photos FOR SELECT TO authenticated
  USING (public.is_staff());
CREATE POLICY "photos_insert_staff" ON public.service_photos FOR INSERT TO authenticated
  WITH CHECK (public.is_staff());
CREATE POLICY "photos_update_staff" ON public.service_photos FOR UPDATE TO authenticated
  USING (public.is_staff());
CREATE POLICY "photos_delete_admin" ON public.service_photos FOR DELETE TO authenticated
  USING (public.is_admin_or_owner());

-- notifikasi: admin/owner
DROP POLICY IF EXISTS "notifications_admin" ON public.outbound_notifications;
CREATE POLICY "notifications_select_admin" ON public.outbound_notifications FOR SELECT TO authenticated
  USING (public.is_admin_or_owner());

-- User yang sudah ada sebelum trigger: buat baris profil default
INSERT INTO public.profiles (id, display_name, role)
SELECT u.id,
  COALESCE(u.raw_user_meta_data->>'display_name', split_part(u.email, '@', 1)),
  'technician'
FROM auth.users u
WHERE NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = u.id);
