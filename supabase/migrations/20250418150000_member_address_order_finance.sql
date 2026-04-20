-- Alamat pelanggan; catatan pin/pola di tiket; biaya sparepart untuk ringkasan laba.

ALTER TABLE public.members
  ADD COLUMN IF NOT EXISTS address text;

ALTER TABLE public.service_orders
  ADD COLUMN IF NOT EXISTS device_lock_note text,
  ADD COLUMN IF NOT EXISTS parts_cost numeric(14, 2);

COMMENT ON COLUMN public.members.address IS 'Alamat pelanggan (diisi admin, dipakai ulang saat intake service).';
COMMENT ON COLUMN public.service_orders.device_lock_note IS 'PIN / pola kunci layar atau catatan akses perangkat.';
COMMENT ON COLUMN public.service_orders.parts_cost IS 'Modal / sparepart (HPP) untuk hitung laba bersih vs total tagihan.';
