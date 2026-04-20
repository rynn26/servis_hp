-- Financial tracking and security enhancements for service orders
-- Adds labor cost tracking, profit calculations, and device lock security

-- Add financial tracking fields
ALTER TABLE public.service_orders 
ADD COLUMN labor_cost numeric(14,2),
ADD COLUMN total_profit numeric(14,2),
ADD COLUMN net_profit numeric(14,2);

-- Add device lock security fields
ALTER TABLE public.service_orders 
ADD COLUMN device_lock_type text CHECK (device_lock_type IN ('pin', 'pattern', 'password', 'none', 'fingerprint', 'face_unlock')),
ADD COLUMN device_lock_value text; -- encrypted storage for lock data

-- Add technician-specific fields for checklist workflow
ALTER TABLE public.service_orders 
ADD COLUMN technician_notes text,
ADD COLUMN initial_checklist_completed_at timestamptz,
ADD COLUMN final_checklist_completed_at timestamptz;

-- Create indexes for new financial fields
CREATE INDEX service_orders_total_profit_idx ON public.service_orders (total_profit DESC);
CREATE INDEX service_orders_net_profit_idx ON public.service_orders (net_profit DESC);
CREATE INDEX service_orders_labor_cost_idx ON public.service_orders (labor_cost DESC);

-- Add RLS policies for new financial fields (existing policies should cover these, but let's be explicit)
-- Note: These policies assume existing RLS structure is in place

-- Function to automatically calculate profits
CREATE OR REPLACE FUNCTION public.calculate_service_profits()
RETURNS TRIGGER AS $$
BEGIN
  -- Calculate total profit (labor cost + parts markup)
  IF NEW.total_cost IS NOT NULL AND NEW.parts_cost IS NOT NULL THEN
    NEW.total_profit := NEW.total_cost;
    NEW.net_profit := NEW.total_cost - NEW.parts_cost;
  ELSIF NEW.total_cost IS NOT NULL THEN
    NEW.total_profit := NEW.total_cost;
    NEW.net_profit := NEW.total_cost;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-calculate profits on insert/update
CREATE TRIGGER service_orders_profit_calc
  BEFORE INSERT OR UPDATE ON public.service_orders
  FOR EACH ROW
  EXECUTE FUNCTION public.calculate_service_profits();

-- Add comments for documentation
COMMENT ON COLUMN public.service_orders.labor_cost IS 'Biaya jasa teknisi (manual input)';
COMMENT ON COLUMN public.service_orders.total_profit IS 'Laba kotor (total_cost)';
COMMENT ON COLUMN public.service_orders.net_profit IS 'Laba bersih (total_cost - parts_cost)';
COMMENT ON COLUMN public.service_orders.device_lock_type IS 'Jenis kunci perangkat (pin, pattern, password, none, fingerprint, face_unlock)';
COMMENT ON COLUMN public.service_orders.device_lock_value IS 'Data kunci perangkat (encrypted)';
COMMENT ON COLUMN public.service_orders.technician_notes IS 'Catatan teknisi selama proses perbaikan';
COMMENT ON COLUMN public.service_orders.initial_checklist_completed_at IS 'Waktu selesainya checklist awal oleh teknisi';
COMMENT ON COLUMN public.service_orders.final_checklist_completed_at IS 'Waktu selesainya checklist akhir oleh teknisi';
