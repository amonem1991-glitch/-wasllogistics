-- =====================================================
-- WASL LOGISTICS — Add Email Fields (Admin + Clients)
-- =====================================================
-- Run this in Supabase SQL Editor
-- =====================================================

-- ─────────────────────────────────────────────────────
-- 1. ADMIN_USERS TABLE - Add Email Fields
-- ─────────────────────────────────────────────────────
ALTER TABLE admin_users 
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS secondary_email TEXT;

-- Create indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_admin_users_email ON admin_users(email);
CREATE INDEX IF NOT EXISTS idx_admin_users_secondary_email ON admin_users(secondary_email);

-- ─────────────────────────────────────────────────────
-- 2. SAVED_CLIENTS TABLE - Add Email Fields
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
-- 3. VERIFICATION QUERIES
-- ─────────────────────────────────────────────────────
-- Check admin_users table
SELECT id, username, email, secondary_email, role, display_name 
FROM admin_users 
ORDER BY id;

-- Check saved_clients table
SELECT id, name, client_code, email, secondary_email, phone, company, country, free_zone
FROM saved_clients 
ORDER BY id;

-- ─────────────────────────────────────────────────────
-- 4. OPTIONAL: Update existing records with emails
-- ─────────────────────────────────────────────────────
-- Example: Update admin user
-- UPDATE admin_users SET email = 'admin@wasllogistics.com' WHERE username = 'admin';

-- Example: Update a client
-- UPDATE saved_clients SET email = 'client@example.com', phone = '+971501234567' WHERE client_code = 'AE210526001';

-- ─────────────────────────────────────────────────────
-- RESULT
-- ─────────────────────────────────────────────────────
-- ✅ admin_users: email, secondary_email added
-- ✅ saved_clients: email, secondary_email, phone, company added
-- ✅ Indexes created for fast lookups
-- =====================================================
