-- Fix RLS for outbound_notifications table to allow staff/triggers to insert notifications.

-- Allow staff to insert notifications (needed for triggers or manual sending)
DROP POLICY IF EXISTS "notifications_insert_staff" ON public.outbound_notifications;
CREATE POLICY "notifications_insert_staff" ON public.outbound_notifications FOR INSERT TO authenticated
  WITH CHECK (public.is_staff());

-- Allow staff to read notifications (broadening from just admin/owner if needed, 
-- but let's stick to is_staff() if technicians should also see them, 
-- or keep it restricted if only admins should manage them).
-- The previous policy was restricted to admin/owner:
-- DROP POLICY IF EXISTS "notifications_select_admin" ON public.outbound_notifications;
-- CREATE POLICY "notifications_select_staff" ON public.outbound_notifications FOR SELECT TO authenticated
--   USING (public.is_staff());

-- Also, it is highly recommended to make the trigger function SECURITY DEFINER
-- so it always has permission to log events and queue notifications regardless of the user's specific RLS.

CREATE OR REPLACE FUNCTION public.log_service_status_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER -- Runs as the creator (postgres)
SET search_path = public
AS $$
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
$$;
