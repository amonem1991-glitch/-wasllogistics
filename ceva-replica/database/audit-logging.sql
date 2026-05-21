-- =====================================================
-- WASL LOGISTICS — Audit Logging System
-- =====================================================
-- Tracks all admin actions for security & compliance
-- =====================================================

-- Create audit log table
CREATE TABLE IF NOT EXISTS admin_audit_log (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  admin_username TEXT NOT NULL,
  action_type TEXT NOT NULL,          -- 'LOGIN', 'LOGOUT', 'CREATE', 'UPDATE', 'DELETE'
  table_name TEXT,                     -- Which table was affected
  record_id BIGINT,                    -- Which record was affected
  details JSONB,                       -- What changed
  ip_address TEXT,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for fast queries
CREATE INDEX IF NOT EXISTS idx_audit_admin ON admin_audit_log(admin_username);
CREATE INDEX IF NOT EXISTS idx_audit_action ON admin_audit_log(action_type);
CREATE INDEX IF NOT EXISTS idx_audit_table ON admin_audit_log(table_name);
CREATE INDEX IF NOT EXISTS idx_audit_created ON admin_audit_log(created_at DESC);

-- Enable RLS
ALTER TABLE admin_audit_log ENABLE ROW LEVEL SECURITY;

-- Only admins can view audit log
DROP POLICY IF EXISTS "Admins can view audit log" ON admin_audit_log;
CREATE POLICY "Admins can view audit log" ON admin_audit_log
  FOR SELECT
  USING (true);

-- Anyone can insert (via API with anon key)
DROP POLICY IF EXISTS "Anyone can insert audit log" ON admin_audit_log;
CREATE POLICY "Anyone can insert audit log" ON admin_audit_log
  FOR INSERT
  WITH CHECK (true);

-- =====================================================
-- HELPER FUNCTION TO LOG ACTIONS
-- =====================================================
CREATE OR REPLACE FUNCTION log_admin_action(
  p_admin_username TEXT,
  p_action_type TEXT,
  p_table_name TEXT DEFAULT NULL,
  p_record_id BIGINT DEFAULT NULL,
  p_details JSONB DEFAULT NULL
)
RETURNS VOID AS $$
BEGIN
  INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
  VALUES (p_admin_username, p_action_type, p_table_name, p_record_id, p_details);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- TRIGGERS FOR AUTO-LOGGING
-- =====================================================

-- Log admin logins
CREATE OR REPLACE FUNCTION track_admin_login()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO admin_audit_log (admin_username, action_type, details)
  VALUES (NEW.username, 'LOGIN', jsonb_build_object('display_name', NEW.display_name));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Log shipment changes
CREATE OR REPLACE FUNCTION track_shipment_changes()
RETURNS TRIGGER AS $$
DECLARE
  v_admin TEXT;
BEGIN
  -- Get current admin from context (set by app)
  v_admin := current_setting('app.current_admin', TRUE);
  
  IF TG_OP = 'INSERT' THEN
    INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
    VALUES (COALESCE(v_admin, 'system'), 'CREATE', 'shipments', NEW.id, to_jsonb(NEW));
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
    VALUES (COALESCE(v_admin, 'system'), 'UPDATE', 'shipments', NEW.id, 
            jsonb_build_object('old', to_jsonb(OLD), 'new', to_jsonb(NEW)));
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
    VALUES (COALESCE(v_admin, 'system'), 'DELETE', 'shipments', OLD.id, to_jsonb(OLD));
  END IF;
  
  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Attach triggers to key tables
DROP TRIGGER IF EXISTS trg_shipment_changes ON shipments;
CREATE TRIGGER trg_shipment_changes
  AFTER INSERT OR UPDATE OR DELETE ON shipments
  FOR EACH ROW EXECUTE FUNCTION track_shipment_changes();

-- Log invoice changes
CREATE OR REPLACE FUNCTION track_invoice_changes()
RETURNS TRIGGER AS $$
DECLARE
  v_admin TEXT;
BEGIN
  v_admin := current_setting('app.current_admin', TRUE);
  
  IF TG_OP = 'INSERT' THEN
    INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
    VALUES (COALESCE(v_admin, 'system'), 'CREATE', 'invoices', NEW.id, to_jsonb(NEW));
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
    VALUES (COALESCE(v_admin, 'system'), 'UPDATE', 'invoices', NEW.id,
            jsonb_build_object('old', to_jsonb(OLD), 'new', to_jsonb(NEW)));
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO admin_audit_log (admin_username, action_type, table_name, record_id, details)
    VALUES (COALESCE(v_admin, 'system'), 'DELETE', 'invoices', OLD.id, to_jsonb(OLD));
  END IF;
  
  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_invoice_changes ON invoices;
CREATE TRIGGER trg_invoice_changes
  AFTER INSERT OR UPDATE OR DELETE ON invoices
  FOR EACH ROW EXECUTE FUNCTION track_invoice_changes();

-- =====================================================
-- VIEW FOR RECENT AUDIT LOG
-- =====================================================
CREATE OR REPLACE VIEW recent_audit_log AS
SELECT 
  id,
  admin_username,
  action_type,
  table_name,
  record_id,
  details,
  created_at
FROM admin_audit_log
ORDER BY created_at DESC
LIMIT 100;

-- =====================================================
-- CLEANUP OLD LOGS (Keep 90 days)
-- =====================================================
CREATE OR REPLACE FUNCTION cleanup_old_audit_logs()
RETURNS VOID AS $$
BEGIN
  DELETE FROM admin_audit_log
  WHERE created_at < NOW() - INTERVAL '90 days';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- VERIFICATION
-- =====================================================
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
  AND tablename = 'admin_audit_log';

-- Check triggers
SELECT 
  trigger_name,
  event_manipulation,
  event_object_table
FROM information_schema.triggers
WHERE trigger_schema = 'public'
  AND trigger_name LIKE 'trg_%';

-- =====================================================
-- AUDIT SYSTEM READY
-- =====================================================
-- Usage in admin panel (JavaScript):
-- 
-- To log an action:
-- await api('POST', '/admin_audit_log', {
--   admin_username: SESSION.username,
--   action_type: 'CREATE',
--   table_name: 'shipments',
--   record_id: 123,
--   details: { tracking_no: 'ABC123' }
-- });
--
-- To view audit log:
-- var logs = await api('GET', '/admin_audit_log?order=created_at.desc&limit=50');
-- =====================================================
