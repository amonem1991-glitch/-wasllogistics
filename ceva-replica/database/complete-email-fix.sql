-- =====================================================
-- WASL LOGISTICS — COMPLETE EMAIL FIX
-- =====================================================
-- Run this ENTIRE script in Supabase SQL Editor
-- =====================================================

-- ─────────────────────────────────────────────────────
-- 1. DISABLE RLS (Required for admin panel)
-- ─────────────────────────────────────────────────────
ALTER TABLE admin_users DISABLE ROW LEVEL SECURITY;

-- ─────────────────────────────────────────────────────
-- 2. ADD EMAIL COLUMNS (Force create)
-- ─────────────────────────────────────────────────────
ALTER TABLE admin_users DROP COLUMN IF EXISTS email;
ALTER TABLE admin_users DROP COLUMN IF EXISTS secondary_email;

ALTER TABLE admin_users ADD COLUMN email TEXT;
ALTER TABLE admin_users ADD COLUMN secondary_email TEXT;

-- ─────────────────────────────────────────────────────
-- 3. CREATE INDEXES
-- ─────────────────────────────────────────────────────
DROP INDEX IF EXISTS idx_admin_users_email;
DROP INDEX IF EXISTS idx_admin_users_secondary_email;

CREATE INDEX idx_admin_users_email ON admin_users(email);
CREATE INDEX idx_admin_users_secondary_email ON admin_users(secondary_email);

-- ─────────────────────────────────────────────────────
-- 4. UPDATE ADMIN EMAIL
-- REPLACE WITH YOUR EMAIL!
-- ─────────────────────────────────────────────────────
UPDATE admin_users 
SET email = 'admin@wasllogistics.com',
    secondary_email = 'backup@wasllogistics.com'
WHERE username = 'admin';

-- ─────────────────────────────────────────────────────
-- 5. VERIFY COLUMNS EXIST
-- ─────────────────────────────────────────────────────
SELECT 
  column_name, 
  data_type,
  is_nullable
FROM information_schema.columns
WHERE table_name = 'admin_users'
  AND column_name IN ('id', 'username', 'email', 'secondary_email', 'password_hash', 'role')
ORDER BY ordinal_position;

-- ─────────────────────────────────────────────────────
-- 6. SHOW ALL USERS
-- ─────────────────────────────────────────────────────
SELECT 
  id,
  username,
  email,
  secondary_email,
  role,
  display_name,
  CASE 
    WHEN password_hash IS NOT NULL AND password_hash != '' THEN '✅'
    ELSE '❌'
  END as has_password
FROM admin_users 
ORDER BY id;

-- ─────────────────────────────────────────────────────
-- 7. TEST LOGIN QUERIES
-- ─────────────────────────────────────────────────────
-- Test 1: Login by username
SELECT 'Username Test' as test, username, email FROM admin_users WHERE username = 'admin';

-- Test 2: Login by email
SELECT 'Email Test' as test, username, email FROM admin_users WHERE email = 'admin@wasllogistics.com';

-- ─────────────────────────────────────────────────────
-- 8. GRANT PERMISSIONS
-- ─────────────────────────────────────────────────────
GRANT ALL ON admin_users TO postgres;
GRANT ALL ON admin_users TO anon;
GRANT ALL ON admin_users TO authenticated;

-- ─────────────────────────────────────────────────────
-- 9. FINAL STATUS
-- ─────────────────────────────────────────────────────
SELECT 
  '✅ COMPLETE' as status,
  COUNT(*) as total_users,
  COUNT(email) as users_with_email
FROM admin_users;

-- =====================================================
-- AFTER RUNNING:
-- 1. Replace 'admin@wasllogistics.com' with YOUR email
-- 2. Run this script
-- 3. Deploy admin.html to Netlify
-- 4. Test login
-- =====================================================
