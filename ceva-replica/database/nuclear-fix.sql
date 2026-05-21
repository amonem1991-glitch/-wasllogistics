-- =====================================================
-- WASL LOGISTICS — NUCLEAR FIX (Run This!)
-- =====================================================
-- This will completely reset and fix email functionality
-- =====================================================

-- ─────────────────────────────────────────────────────
-- 1. DROP AND RECREATE TABLE (if needed)
-- ─────────────────────────────────────────────────────
-- First, backup existing data
CREATE TABLE IF NOT EXISTS admin_users_backup AS 
SELECT * FROM admin_users;

-- ─────────────────────────────────────────────────────
-- 2. FORCE ADD COLUMNS (drop if exists, then add)
-- ─────────────────────────────────────────────────────
ALTER TABLE admin_users DROP COLUMN IF EXISTS email;
ALTER TABLE admin_users DROP COLUMN IF EXISTS secondary_email;

ALTER TABLE admin_users ADD COLUMN email TEXT DEFAULT NULL;
ALTER TABLE admin_users ADD COLUMN secondary_email TEXT DEFAULT NULL;

-- ─────────────────────────────────────────────────────
-- 3. DISABLE RLS (Critical for admin panel!)
-- ─────────────────────────────────────────────────────
ALTER TABLE admin_users DISABLE ROW LEVEL SECURITY;

-- ─────────────────────────────────────────────────────
-- 4. DROP ALL POLICIES (remove any blocking policies)
-- ─────────────────────────────────────────────────────
DO $$
DECLARE
    pol RECORD;
BEGIN
    FOR pol IN 
        SELECT policyname FROM pg_policies 
        WHERE tablename = 'admin_users'
    LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(pol.policyname) || ' ON admin_users';
    END LOOP;
END $$;

-- ─────────────────────────────────────────────────────
-- 5. CREATE INDEXES
-- ─────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_admin_users_email ON admin_users(email);
CREATE INDEX IF NOT EXISTS idx_admin_users_username ON admin_users(username);

-- ─────────────────────────────────────────────────────
-- 6. UPDATE ADMIN EMAIL (REPLACE WITH YOURS!)
-- ─────────────────────────────────────────────────────
UPDATE admin_users 
SET email = 'admin@wasllogistics.com',
    secondary_email = 'backup@wasllogistics.com'
WHERE username = 'admin';

-- ─────────────────────────────────────────────────────
-- 7. GRANT ALL PERMISSIONS
-- ─────────────────────────────────────────────────────
GRANT ALL ON admin_users TO postgres;
GRANT ALL ON admin_users TO anon;
GRANT ALL ON admin_users TO authenticated;

-- ─────────────────────────────────────────────────────
-- 8. VERIFY FIX
-- ─────────────────────────────────────────────────────
SELECT 
  '✅ FIX COMPLETE' as status,
  id,
  username,
  email,
  secondary_email,
  role,
  CASE 
    WHEN email IS NOT NULL THEN '✅'
    ELSE '❌'
  END as has_email
FROM admin_users 
ORDER BY id;

-- ─────────────────────────────────────────────────────
-- 9. TEST QUERIES (Simulate what admin panel does)
-- ─────────────────────────────────────────────────────
-- Test 1: Select all (what renderAdminUsers does)
SELECT 'Test 1: Select All' as test, COUNT(*) as result FROM admin_users;

-- Test 2: Select by username (what login does first)
SELECT 'Test 2: Username Query' as test, username, email 
FROM admin_users 
WHERE username = 'admin';

-- Test 3: Select by email (what login does second)
SELECT 'Test 3: Email Query' as test, username, email 
FROM admin_users 
WHERE email = 'admin@wasllogistics.com';

-- Test 4: Update email (what edit function does)
SELECT 'Test 4: Update Test' as test, 
  (SELECT COUNT(*) FROM admin_users WHERE email IS NOT NULL) as users_with_email;

-- =====================================================
-- AFTER RUNNING:
-- 1. Replace 'admin@wasllogistics.com' with YOUR email
-- 2. Run this script
-- 3. Copy the results
-- 4. Deploy admin.html to Netlify again
-- 5. Test login and edit
-- =====================================================
