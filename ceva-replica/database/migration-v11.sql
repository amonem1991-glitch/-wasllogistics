-- Ensure saved_clients table exists with all columns
CREATE TABLE IF NOT EXISTS saved_clients (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS legal_name TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS country TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS tax_number TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS email TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS phone TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS address TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS client_code TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS payment_terms INT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS payment_start INT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS created_by TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS created_by_role TEXT;
ALTER TABLE saved_clients DISABLE ROW LEVEL SECURITY;

-- tax_status on invoice charges
ALTER TABLE invoice_charges ADD COLUMN IF NOT EXISTS tax_status TEXT DEFAULT 'Excluded';
