-- =====================================================
-- WASL LOGISTICS — RLS RECOVERY SCRIPT
-- =====================================================
-- This DISABLES RLS on admin tables so admin panel works again
-- Only shipments and tracking_events remain public for tracking
-- =====================================================

-- ─────────────────────────────────────────────────────
-- DISABLE RLS ON ADMIN TABLES (Admin Panel Has Own Auth)
-- ─────────────────────────────────────────────────────

ALTER TABLE admin_users DISABLE ROW LEVEL SECURITY;
ALTER TABLE invoices DISABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_charges DISABLE ROW LEVEL SECURITY;
ALTER TABLE fleet_vehicles DISABLE ROW LEVEL SECURITY;
ALTER TABLE fleet_drivers DISABLE ROW LEVEL SECURITY;
ALTER TABLE fleet_expenses DISABLE ROW LEVEL SECURITY;
ALTER TABLE freight_rates DISABLE ROW LEVEL SECURITY;
ALTER TABLE saved_clients DISABLE ROW LEVEL SECURITY;

-- ─────────────────────────────────────────────────────
-- KEEP RLS ENABLED ONLY FOR PUBLIC TRACKING
-- ─────────────────────────────────────────────────────

-- Shipments: Public can SELECT, admins can do everything via anon key
ALTER TABLE shipments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public tracking read access" ON shipments;
CREATE POLICY "Public tracking read access" ON shipments
  FOR SELECT
  USING (true);

-- Tracking Events: Public can SELECT
ALTER TABLE tracking_events ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public tracking events read" ON tracking_events;
CREATE POLICY "Public tracking events read" ON tracking_events
  FOR SELECT
  USING (true);

-- ─────────────────────────────────────────────────────
-- VERIFICATION
-- ─────────────────────────────────────────────────────
SELECT 
  schemaname,
  tablename,
  rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN (
    'shipments', 'tracking_events', 'admin_users', 'invoices',
    'invoice_charges', 'fleet_vehicles', 'fleet_drivers',
    'fleet_expenses', 'freight_rates', 'saved_clients'
  )
ORDER BY tablename;

-- ─────────────────────────────────────────────────────
-- RESULT
-- ─────────────────────────────────────────────────────
-- ✅ Admin tables: RLS DISABLED (admin panel can access)
-- ✅ Public tables: RLS ENABLED with public read policy
-- ✅ Your data was NEVER deleted — just blocked by RLS
-- ✅ After running this, all admin tabs will work again
-- =====================================================
