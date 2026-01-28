-- Fix all remaining security issues

-- 1. Drop and recreate view with masked account number
DROP VIEW IF EXISTS public.payment_settings_public;

CREATE VIEW public.payment_settings_public 
WITH (security_invoker = true)
AS
SELECT 
  id,
  payment_type,
  payment_name,
  -- Mask account number: show only last 4 digits
  CASE 
    WHEN account_number IS NOT NULL AND length(account_number) > 4 
    THEN '****' || right(account_number, 4)
    ELSE account_number
  END as account_number_masked,
  account_holder,
  qris_image_url,
  is_active
FROM public.payment_settings
WHERE is_active = true;

GRANT SELECT ON public.payment_settings_public TO anon, authenticated;

-- 2. Remove the overly permissive policy we just added and keep only admin access for full data
DROP POLICY IF EXISTS "Anyone can view payment settings public view" ON public.payment_settings;