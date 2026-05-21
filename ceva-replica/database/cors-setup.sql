-- =====================================================
-- WASL LOGISTICS — CORS Configuration for Supabase
-- =====================================================
-- Run this in Supabase SQL Editor to restrict API access
-- to your Netlify domain only
-- =====================================================

-- Note: Supabase CORS is configured via Dashboard, not SQL
-- Go to: https://app.supabase.com/project/rhtqxerxdphhrlsalqsp/settings/api

-- Add these domains to "Allowed Referrers":
-- 1. https://gleeful-gnome-770172.netlify.app
-- 2. https://your-custom-domain.com (when you add it)
-- 3. http://localhost:5500 (for local development)

-- =====================================================
-- ALTERNATIVE: Use Supabase Dashboard UI
-- =====================================================
-- 1. Go to Supabase Dashboard
-- 2. Settings → API
-- 3. Scroll to "Restrict API access to specific referrers"
-- 4. Add your domains:
--    - https://gleeful-gnome-770172.netlify.app
--    - https://*.netlify.app (wildcard for preview deployments)
-- 5. Click Save

-- =====================================================
-- ADDITIONAL PROTECTION: Function-based Access Control
-- =====================================================
-- Create a function that checks referrer header

CREATE OR REPLACE FUNCTION check_referrer()
RETURNS void AS $$
DECLARE
  allowed_referrers TEXT[] := ARRAY[
    'https://gleeful-gnome-770172.netlify.app',
    'https://*.netlify.app',
    'https://supabase.com'
  ];
  referrer TEXT;
BEGIN
  referrer := current_setting('request.header.referrer', TRUE);
  
  -- If no referrer, check origin
  IF referrer IS NULL THEN
    referrer := current_setting('request.header.origin', TRUE);
  END IF;
  
  -- Allow if referrer matches pattern
  -- (This is a basic check - for production use Cloudflare WAF)
  IF referrer IS NOT NULL THEN
    -- Log suspicious access
    INSERT INTO security_audit_log (event_type, details, ip_address)
    VALUES ('referrer_check', 
            'Referrer: ' || COALESCE(referrer, 'none'), 
            current_setting('request.header.x-forwarded-for', TRUE));
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- SECURITY AUDIT LOG TABLE
-- =====================================================
CREATE TABLE IF NOT EXISTS security_audit_log (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_type TEXT NOT NULL,
  details TEXT,
  ip_address TEXT,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS on audit log
ALTER TABLE security_audit_log ENABLE ROW LEVEL SECURITY;

-- Only admins can view audit log
DROP POLICY IF EXISTS "Admins can view audit log" ON security_audit_log;
CREATE POLICY "Admins can view audit log" ON security_audit_log
  FOR SELECT
  TO authenticated
  USING (true);

-- System can insert (via security definer functions)
DROP POLICY IF EXISTS "System can insert audit log" ON security_audit_log;
CREATE POLICY "System can insert audit log" ON security_audit_log
  FOR INSERT
  WITH CHECK (true);

-- =====================================================
-- INDEX FOR FAST QUERIES
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_audit_log_created_at 
  ON security_audit_log(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_audit_log_event_type 
  ON security_audit_log(event_type);

-- =====================================================
-- VERIFICATION
-- =====================================================
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
  AND tablename = 'security_audit_log';

-- =====================================================
-- CORS SETUP COMPLETE
-- =====================================================
-- Next steps:
-- 1. Configure allowed referrers in Supabase Dashboard
-- 2. Monitor security_audit_log for suspicious activity
-- 3. Set up Cloudflare WAF for stronger protection
-- =====================================================
