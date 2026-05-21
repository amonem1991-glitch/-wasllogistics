-- =====================================================
-- WASL LOGISTICS — Add Email Fields to Admin Users
-- =====================================================
-- Run this in Supabase SQL Editor
-- =====================================================

-- Add email columns to admin_users table
ALTER TABLE admin_users 
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS secondary_email TEXT;

-- Create index on email for faster lookups
CREATE INDEX IF NOT EXISTS idx_admin_users_email ON admin_users(email);
CREATE INDEX IF NOT EXISTS idx_admin_users_secondary_email ON admin_users(secondary_email);

-- Add unique constraint on primary email (optional - prevents duplicate emails)
-- ALTER TABLE admin_users ADD CONSTRAINT unique_email UNIQUE (email);

-- Update existing admin user(s) with email if needed
-- UPDATE admin_users SET email = 'your-email@example.com' WHERE username = 'admin';

-- Verification query
SELECT id, username, email, secondary_email, role, display_name 
FROM admin_users 
ORDER BY id;

-- =====================================================
-- RESULT
-- =====================================================
-- ✅ email column added
-- ✅ secondary_email column added
-- ✅ Indexes created for fast lookups
-- =====================================================
