-- =====================================================
-- WASL LOGISTICS — Complete Email Setup
-- =====================================================
-- Run this in Supabase SQL Editor
-- =====================================================

-- ─────────────────────────────────────────────────────
-- 1. ADD EMAIL COLUMNS TO ADMIN_USERS
-- ─────────────────────────────────────────────────────
ALTER TABLE admin_users 
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS secondary_email TEXT;

-- Create indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_admin_users_email ON admin_users(email);
CREATE INDEX IF NOT EXISTS idx_admin_users_secondary_email ON admin_users(secondary_email);

-- ─────────────────────────────────────────────────────
-- 2. ADD EMAIL COLUMNS TO SAVED_CLIENTS
-- ─────────────────────────────────────────────────────
ALTER TABLE saved_clients 
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS secondary_email TEXT,
ADD COLUMN IF NOT EXISTS phone TEXT,
ADD COLUMN IF NOT EXISTS company TEXT;

-- Create indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_saved_clients_email ON saved_clients(email);
CREATE INDEX IF NOT EXISTS idx_saved_clients_secondary_email ON saved_clients(secondary_email);

-- ─────────────────────────────────────────────────────
-- 3. UPDATE YOUR ADMIN EMAIL
-- ─────────────────────────────────────────────────────
-- Replace with YOUR actual email address
UPDATE admin_users 
SET email = 'your-email@wasllogistics.com',
    secondary_email = 'backup@wasllogistics.com'
WHERE username = 'admin';

-- ─────────────────────────────────────────────────────
-- 4. VERIFICATION QUERIES
-- ─────────────────────────────────────────────────────
-- Check admin_users table
SELECT id, username, email, secondary_email, role, display_name 
FROM admin_users 
ORDER BY id;

-- Check saved_clients table
SELECT id, name, client_code, email, secondary_email, phone, company, country
FROM saved_clients 
ORDER BY id;

-- ─────────────────────────────────────────────────────
-- 5. OPTIONAL: ADD NEW ADMIN USER WITH EMAIL
-- ─────────────────────────────────────────────────────
-- Uncomment and customize to create a new admin user

/*
INSERT INTO admin_users (username, email, secondary_email, password_hash, role, display_name, created_by, created_by_role)
VALUES (
  'newadmin',
  'newadmin@wasllogistics.com',
  'backup@wasllogistics.com',
  '', -- Set password via admin panel
  'admin',
  'New Admin User',
  'system',
  'super'
);
*/

-- ─────────────────────────────────────────────────────
-- 6. OPTIONAL: UPDATE CLIENT EMAILS
-- ─────────────────────────────────────────────────────
-- Example: Update a client's email
-- UPDATE saved_clients 
-- SET email = 'client@example.com',
--     secondary_email = 'backup@example.com',
--     phone = '+971501234567',
--     company = 'Client Company LLC'
-- WHERE client_code = 'AE210526001';

-- ─────────────────────────────────────────────────────
-- RESULT
-- ─────────────────────────────────────────────────────
-- ✅ admin_users: email, secondary_email added
-- ✅ saved_clients: email, secondary_email, phone, company added
-- ✅ Indexes created for fast lookups
-- ✅ Admin email updated (if you replaced placeholder)
-- =====================================================

-- ─────────────────────────────────────────────────────
-- NEXT STEPS
-- ─────────────────────────────────────────────────────
-- 1. Replace 'your-email@wasllogistics.com' with your email
-- 2. Run this script in Supabase SQL Editor
-- 3. Deploy updated admin.html to Netlify
-- 4. Login with username (email login works after columns exist)
-- 5. Go to Tools → Manage Users → Edit emails
-- =====================================================
