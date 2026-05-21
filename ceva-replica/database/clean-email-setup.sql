-- =====================================================
-- WASL LOGISTICS — CLEAN EMAIL SETUP
-- =====================================================
-- Run this ENTIRE script in Supabase SQL Editor
-- REPLACE 'your-email@example.com' with YOUR actual email
-- =====================================================

DO $$
DECLARE
    tbl_name TEXT;
BEGIN
    -- Find the admin users table (not sequence)
    SELECT c.relname INTO tbl_name
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE c.relname LIKE '%admin%user%'
      AND c.relkind = 'r'  -- Only tables, not sequences
      AND n.nspname = 'public'
    LIMIT 1;
    
    IF tbl_name IS NOT NULL THEN
        RAISE NOTICE 'Found table: %', tbl_name;
        
        -- Disable RLS (required for admin panel)
        EXECUTE format('ALTER TABLE %I DISABLE ROW LEVEL SECURITY', tbl_name);
        
        -- Add email columns
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS email TEXT', tbl_name);
        EXECUTE format('ALTER TABLE %I ADD COLUMN IF NOT EXISTS secondary_email TEXT', tbl_name);
        
        -- Create indexes for fast lookups
        EXECUTE format('CREATE INDEX IF NOT EXISTS idx_admin_email ON %I (email)', tbl_name);
        EXECUTE format('CREATE INDEX IF NOT EXISTS idx_admin_username ON %I (username)', tbl_name);
        
        -- Update YOUR admin email (REPLACE WITH YOURS!)
        EXECUTE format(
            'UPDATE %I SET email = ''your-email@example.com'', secondary_email = ''backup@example.com'' WHERE username = ''admin''',
            tbl_name
        );
        
        -- Grant permissions (allow admin panel to manage users)
        EXECUTE format('GRANT ALL ON %I TO anon', tbl_name);
        EXECUTE format('GRANT ALL ON %I TO authenticated', tbl_name);
        
        RAISE NOTICE '✅ SETUP COMPLETE!';
    ELSE
        RAISE NOTICE '❌ Admin users table not found!';
    END IF;
END $$;

-- =====================================================
-- VERIFICATION
-- =====================================================
-- This shows your admin users with emails
SELECT 
  id,
  username,
  email,
  secondary_email,
  role,
  display_name,
  CASE 
    WHEN email IS NOT NULL THEN '✅'
    ELSE '❌'
  END as email_status
FROM "admin users" 
ORDER BY id;

-- =====================================================
-- TEST LOGIN QUERIES
-- =====================================================
-- Test 1: Login by username
SELECT 'Username Login Test' as test, username, email 
FROM "admin users" 
WHERE username = 'admin';

-- Test 2: Login by email
SELECT 'Email Login Test' as test, username, email 
FROM "admin users" 
WHERE email = 'your-email@example.com';

-- =====================================================
-- AFTER RUNNING:
-- 1. Replace 'your-email@example.com' with YOUR email
-- 2. Run this script
-- 3. Deploy updated files to Netlify
-- 4. Test login with email
-- 5. Go to 👤 Users tab to manage users
-- =====================================================
