-- Service HP: schema awal untuk Admin / Monitoring / Member (1 database Supabase).
-- Jalankan lewat Supabase CLI atau SQL Editor di dashboard.
-- Zona waktu estimasi disarankan disimpan sebagai timestamptz (set dari app dengan TZ toko).

-- ENUM status operasional (nilai stabil untuk kode; label Indonesia di aplikasi)
CREATE TYPE public.service_status AS ENUM (
  'waiting',                 -- Menunggu
  'diagnosis',               -- Diagnosa
  'in_progress',             -- Proses
  'pending',                 -- Pending (sparepart, dll.)
  'awaiting_confirmation',   -- Menunggu konfirmasi biaya
  'completed',               -- Selesai
  'cancelled',               -- Dibatalkan
  'cannot_repair'            -- Tidak bisa diperbaiki
);

CREATE TYPE public.photo_kind AS ENUM (
  'front',
  'back',
  'damage',
  'after_repair'
);

-- Pelanggan / member (identifikasi via WA + QR/NFC)
CREATE TABLE public.members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  name text NOT NULL,
  whatsapp_raw text NOT NULL,
  whatsapp_normalized text NOT NULL,
  qr_token text UNIQUE NOT NULL DEFAULT encode(gen_random_bytes(16), 'hex'),
  nfc_uid text UNIQUE,
  notes text,
  CONSTRAINT members_whatsapp_normalized_check CHECK (whatsapp_normalized ~ '^[0-9]{8,15}$')
);

CREATE UNIQUE INDEX members_whatsapp_normalized_uidx ON public.members (whatsapp_normalized);

-- Antrian / tiket service
CREATE TABLE public.service_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  member_id uuid NOT NULL REFERENCES public.members (id) ON DELETE RESTRICT,
  ticket_number text NOT NULL UNIQUE,
  device_brand text NOT NULL,
  device_model text NOT NULL,
  device_type text NOT NULL DEFAULT 'smartphone',
  complaint text NOT NULL,
  estimated_done_at timestamptz,
  status public.service_status NOT NULL DEFAULT 'waiting',
  initial_checklist jsonb NOT NULL DEFAULT '{}'::jsonb,
  initial_agreed_at timestamptz,
  final_checklist jsonb NOT NULL DEFAULT '{}'::jsonb,
  final_completed_at timestamptz,
  repair_summary text,
  total_cost numeric(14, 2),
  warranty_terms text,
  assigned_technician_id uuid REFERENCES auth.users (id) ON DELETE SET NULL,
  intake_receipt_printed_at timestamptz,
  final_receipt_printed_at timestamptz,
  whatsapp_notify_completed_at timestamptz
);

CREATE INDEX service_orders_member_id_idx ON public.service_orders (member_id);
CREATE INDEX service_orders_status_idx ON public.service_orders (status);
CREATE INDEX service_orders_created_at_idx ON public.service_orders (created_at DESC);

-- Riwayat status (audit & dashboard)
CREATE TABLE public.service_status_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  service_order_id uuid NOT NULL REFERENCES public.service_orders (id) ON DELETE CASCADE,
  old_status public.service_status,
  new_status public.service_status NOT NULL,
  note text,
  actor_id uuid REFERENCES auth.users (id) ON DELETE SET NULL
);

CREATE INDEX service_status_events_order_idx ON public.service_status_events (service_order_id, created_at DESC);

-- Foto dokumentasi (path di Storage Supabase, bucket: service-photos)
CREATE TABLE public.service_photos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  service_order_id uuid NOT NULL REFERENCES public.service_orders (id) ON DELETE CASCADE,
  kind public.photo_kind NOT NULL,
  storage_path text NOT NULL,
  caption text
);

CREATE INDEX service_photos_order_idx ON public.service_photos (service_order_id);

-- Notifikasi keluar (WhatsApp via Edge Function / provider — diisi dari trigger atau app)
CREATE TABLE public.outbound_notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  service_order_id uuid REFERENCES public.service_orders (id) ON DELETE SET NULL,
  channel text NOT NULL DEFAULT 'whatsapp',
  to_whatsapp_normalized text NOT NULL,
  template text NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  sent_at timestamptz,
  last_error text
);

-- ---------- Fungsi util ----------
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER members_set_updated_at
  BEFORE UPDATE ON public.members
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER service_orders_set_updated_at
  BEFORE UPDATE ON public.service_orders
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Normalisasi nomor WA: hanya digit (validasi panjang di aplikasi / constraint kolom)
CREATE OR REPLACE FUNCTION public.normalize_whatsapp(input text)
RETURNS text AS $$
  SELECT nullif(regexp_replace(coalesce(input, ''), '\D', '', 'g'), '');
$$ LANGUAGE sql IMMUTABLE;

-- Nomor tiket: SRV-YYYYMMDD-XXXX (urutan per hari, timezone Asia/Jakarta)
CREATE OR REPLACE FUNCTION public.next_ticket_number()
RETURNS text AS $$
DECLARE
  d text;
  n int;
BEGIN
  d := to_char((now() AT TIME ZONE 'Asia/Jakarta')::date, 'YYYYMMDD');
  SELECT coalesce(max(
    (substring(o.ticket_number from 'SRV-' || d || '-(\d+)$'))::int
  ), 0) + 1 INTO n
  FROM public.service_orders o
  WHERE o.ticket_number ~ ('^SRV-' || d || '-\d{4}$');
  RETURN 'SRV-' || d || '-' || lpad(n::text, 4, '0');
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.assign_ticket_number()
RETURNS trigger AS $$
BEGIN
  IF NEW.ticket_number IS NULL OR btrim(NEW.ticket_number) = '' THEN
    NEW.ticket_number := public.next_ticket_number();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER service_orders_assign_ticket
  BEFORE INSERT ON public.service_orders
  FOR EACH ROW EXECUTE FUNCTION public.assign_ticket_number();

-- Log perubahan status
CREATE OR REPLACE FUNCTION public.log_service_status_change()
RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO public.service_status_events (service_order_id, old_status, new_status)
    VALUES (NEW.id, NULL, NEW.status);
    RETURN NEW;
  END IF;
  IF TG_OP = 'UPDATE' AND (OLD.status IS DISTINCT FROM NEW.status) THEN
    INSERT INTO public.service_status_events (service_order_id, old_status, new_status)
    VALUES (NEW.id, OLD.status, NEW.status);
  END IF;
  IF TG_OP = 'UPDATE' AND NEW.status = 'completed' AND OLD.status IS DISTINCT FROM 'completed' THEN
    INSERT INTO public.outbound_notifications (service_order_id, to_whatsapp_normalized, template, payload)
    SELECT NEW.id, m.whatsapp_normalized, 'service_completed',
      jsonb_build_object(
        'name', m.name,
        'ticket', NEW.ticket_number
      )
    FROM public.members m WHERE m.id = NEW.member_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER service_orders_status_log
  AFTER INSERT OR UPDATE ON public.service_orders
  FOR EACH ROW EXECUTE FUNCTION public.log_service_status_change();

-- View aman untuk layar monitoring (tanpa complaint / biaya); sesuaikan RLS di bawah.
CREATE OR REPLACE VIEW public.queue_for_display AS
SELECT
  o.id,
  o.ticket_number,
  o.status,
  o.estimated_done_at,
  o.device_brand,
  o.device_model,
  o.device_type,
  o.created_at,
  m.name AS customer_name
FROM public.service_orders o
JOIN public.members m ON m.id = o.member_id;

-- Realtime: replikasi perubahan antrian
ALTER PUBLICATION supabase_realtime ADD TABLE public.service_orders;

-- ---------- RLS ----------
-- Aktifkan RLS; sesuaikan policy dengan model auth toko (staff login vs layar publik).

ALTER TABLE public.members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_status_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.outbound_notifications ENABLE ROW LEVEL SECURITY;

-- Contoh DEV: pengguna terautentikasi boleh semua (ganti dengan peran admin/teknisi).
CREATE POLICY "authenticated_full_members"
  ON public.members FOR ALL TO authenticated
  USING (true) WITH CHECK (true);

CREATE POLICY "authenticated_full_service_orders"
  ON public.service_orders FOR ALL TO authenticated
  USING (true) WITH CHECK (true);

CREATE POLICY "authenticated_read_events"
  ON public.service_status_events FOR ALL TO authenticated
  USING (true) WITH CHECK (true);

CREATE POLICY "authenticated_full_photos_meta"
  ON public.service_photos FOR ALL TO authenticated
  USING (true) WITH CHECK (true);

CREATE POLICY "authenticated_read_notifications"
  ON public.outbound_notifications FOR SELECT TO authenticated
  USING (true);

-- Monitoring: gunakan akun terautentikasi khusus (peran display) atau session staff.
-- Jangan beri anon SELECT ke service_orders mentah agar complaint & relasi tidak bocor.

COMMENT ON VIEW public.queue_for_display IS
  'Kolom minimal untuk TV; untuk anon, buat policy SELECT hanya pada view ini (security_invoker) atau API terpisah.';
