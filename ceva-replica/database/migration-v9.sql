-- Ensure saved_clients table exists
CREATE TABLE IF NOT EXISTS saved_clients (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Payment terms on client profiles
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS payment_terms INT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS payment_start INT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS legal_name TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS tax_number TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS email TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS phone TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS address TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS client_code TEXT;
ALTER TABLE saved_clients DISABLE ROW LEVEL SECURITY;

-- Invoices table
CREATE TABLE IF NOT EXISTS invoices (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  invoice_no TEXT NOT NULL UNIQUE,
  client_name TEXT,
  client_code TEXT,
  shipment_tracking_no TEXT,
  status TEXT DEFAULT 'Draft',
  payment_terms INT,
  subtotal NUMERIC(12,2) DEFAULT 0,
  tax_rate NUMERIC(5,2) DEFAULT 0,
  tax_amount NUMERIC(12,2) DEFAULT 0,
  total NUMERIC(12,2) DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  created_by TEXT,
  created_by_role TEXT
);

-- Invoice line items (charge components)
CREATE TABLE IF NOT EXISTS invoice_charges (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  invoice_id BIGINT REFERENCES invoices(id) ON DELETE CASCADE,
  description TEXT,
  charge_type TEXT,
  quantity NUMERIC(10,2) DEFAULT 1,
  unit_price NUMERIC(12,2) DEFAULT 0,
  amount NUMERIC(12,2) DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE invoices DISABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_charges DISABLE ROW LEVEL SECURITY;
