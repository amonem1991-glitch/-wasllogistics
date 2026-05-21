-- =====================================================
-- WASL LOGISTICS — FIX EMAIL LOGIN & EDIT
-- =====================================================
-- Run this ENTIRE script in Supabase SQL Editor
-- This will fix email login and user editing
-- =====================================================

-- ─────────────────────────────────────────────────────
-- STEP 1: DROP EXISTING POLICIES (if any)
-- ─────────────────────────────────────────────────────
DROP POLICY IF EXISTS "Admins can view all" ON admin_users;
DROP POLICY IF EXISTS "Admins can insert" ON admin_users;
DROP POLICY IF EXISTS "Admins can update own" ON admin_users;
DROP POLICY IF EXISTS "Admins can delete" ON admin_users;
DROP POLICY IF EXISTS "Public can view admin_users" ON admin_users;

-- ─────────────────────────────────────────────────────
-- STEP 2: DISABLE RLS ON ADMIN_USERS
-- ─────────────────────────────────────────────────────
-- This allows admin panel to manage users without Supabase Auth
ALTER TABLE admin_users DISABLE ROW LEVEL SECURITY;

-- ─────────────────────────────────────────────────────
-- STEP 3: ADD EMAIL COLUMNS (IF NOT EXISTS)
-- ─────────────────────────────────────────────────────
DO $$
BEGIN
  -- Add email column if not exists
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                 WHERE table_name = 'admin_users' AND column_name = 'email') THEN
    ALTER TABLE admin_users ADD COLUMN email TEXT;
  END IF;
  
  -- Add secondary_email column if not exists
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                 WHERE table_name = 'admin_users' AND column_name = 'secondary_email') THEN
    ALTER TABLE admin_users ADD COLUMN secondary_email TEXT;
  END IF;
END $$;

-- ─────────────────────────────────────────────────────
-- STEP 4: CREATE INDEXES
-- ─────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_admin_users_email ON admin_users(email);
CREATE INDEX IF NOT EXISTS idx_admin_users_secondary_email ON admin_users(secondary_email);
CREATE INDEX IF NOT EXISTS idx_admin_users_username ON admin_users(username);

-- ─────────────────────────────────────────────────────
-- STEP 5: UPDATE ADMIN EMAIL
-- ─────────────────────────────────────────────────────
-- Replace with YOUR email address
UPDATE admin_users 
SET email = 'admin@wasllogistics.com',
    secondary_email = 'backup@wasllogistics.com'
WHERE username = 'admin';

-- ─────────────────────────────────────────────────────
-- STEP 6: VERIFY COLUMNS EXIST
-- ─────────────────────────────────────────────────────
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'admin_users'
  AND column_name IN ('id', 'username', 'email', 'secondary_email', 'password_hash', 'role', 'display_name')
ORDER BY ordinal_position;

-- ─────────────────────────────────────────────────────
-- STEP 7: SHOW ALL ADMIN USERS
-- ─────────────────────────────────────────────────────
SELECT 
  id,
  username,
  email,
  secondary_email,
  role,
  display_name,
  CASE 
    WHEN email IS NOT NULL THEN '✅ Has Email'
    ELSE '❌ No Email'
  END as email_status
FROM admin_users 
ORDER BY id;

-- ─────────────────────────────────────────────────────
-- STEP 8: TEST QUERY (Simulate Login)
-- ─────────────────────────────────────────────────────
-- This tests if email login will work
SELECT 
  'Username Login Test' as test_type,
  username,
  email,
  CASE WHEN password_hash IS NOT NULL AND password_hash != '' THEN '✅ Has Password' ELSE '❌ No Password' END as password_status
FROM admin_users 
WHERE username = 'admin'

UNION ALL

SELECT 
  'Email Login Test' as test_type,
  username,
  email,
  CASE WHEN password_hash IS NOT NULL AND password_hash != '' THEN '✅ Has Password' ELSE '❌ No Password' END as password_status
FROM admin_users 
WHERE email = 'admin@wasllogistics.com';

-- ─────────────────────────────────────────────────────
-- STEP 9: GRANT PERMISSIONS (if needed)
-- ─────────────────────────────────────────────────────
-- Ensure anon role can access admin_users (for admin panel)
GRANT SELECT, INSERT, UPDATE, DELETE ON admin_users TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON admin_users TO authenticated;

-- ─────────────────────────────────────────────────────
-- STEP 10: FINAL VERIFICATION
-- ─────────────────────────────────────────────────────
SELECT 
  '✅ SETUP COMPLETE' as status,
  (SELECT COUNT(*) FROM admin_users) as total_users,
  (SELECT COUNT(*) FROM admin_users WHERE email IS NOT NULL) as users_with_email,
  (SELECT COUNT(*) FROM admin_users WHERE username = 'admin' AND email IS NOT NULL) as admin_has_email;

-- =====================================================
-- POST-SCRIPT CHECKLIST
-- =====================================================
-- ✅ Run this script in Supabase SQL Editor
-- ✅ Replace 'admin@wasllogistics.com' with your email BEFORE running
-- ✅ After running, deploy updated admin.html to Netlify
-- ✅ Test login with username (should work)
-- ✅ Test login with email (should work)
-- ✅ Test edit user emails in admin panel
-- =====================================================
