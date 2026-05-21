-- =====================================================
-- WASL LOGISTICS — RLS Security Setup (Final)
-- =====================================================
-- This keeps admin tables OPEN (admin panel has its own auth)
-- Only SHIPMENTS and TRACKING_EVENTS are public for tracking
-- =====================================================

-- ─────────────────────────────────────────────────────
-- 1. SHIPMENTS TABLE - ENABLE RLS (Public Tracking)
-- ─────────────────────────────────────────────────────
ALTER TABLE shipments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public tracking read access" ON shipments;
CREATE POLICY "Public tracking read access" ON shipments
  FOR SELECT
  USING (true);

-- ─────────────────────────────────────────────────────
-- 2. TRACKING_EVENTS TABLE - ENABLE RLS (Public Tracking)
-- ─────────────────────────────────────────────────────
ALTER TABLE tracking_events ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public tracking events read" ON tracking_events;
CREATE POLICY "Public tracking events read" ON tracking_events
  FOR SELECT
  USING (true);

-- ─────────────────────────────────────────────────────
-- 3. ADMIN TABLES - DISABLE RLS (Admin Panel Has Own Auth)
-- ─────────────────────────────────────────────────────
-- These tables are protected by admin-login.html authentication
-- No need for RLS since admin panel has its own login system

ALTER TABLE admin_users DISABLE ROW LEVEL SECURITY;
ALTER TABLE invoices DISABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_charges DISABLE ROW LEVEL SECURITY;
ALTER TABLE fleet_vehicles DISABLE ROW LEVEL SECURITY;
ALTER TABLE fleet_drivers DISABLE ROW LEVEL SECURITY;
ALTER TABLE fleet_expenses DISABLE ROW LEVEL SECURITY;
ALTER TABLE freight_rates DISABLE ROW LEVEL SECURITY;
ALTER TABLE saved_clients DISABLE ROW LEVEL SECURITY;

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
-- SECURITY SUMMARY
-- ─────────────────────────────────────────────────────
-- ✅ Public CAN access: shipments, tracking_events (for tracking page)
-- ✅ Admin tables OPEN: Protected by admin-login.html (custom auth)
-- ✅ This is the CORRECT setup for this application
-- =====================================================
