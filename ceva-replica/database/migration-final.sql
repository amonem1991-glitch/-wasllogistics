-- Create saved_clients if missing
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
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS free_zone BOOLEAN DEFAULT false;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS client_username TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS client_password_hash TEXT;
ALTER TABLE saved_clients DISABLE ROW LEVEL SECURITY;

-- Create invoices and invoice_charges if missing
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
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS base_currency TEXT DEFAULT 'AED';
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS margin_applied BOOLEAN DEFAULT false;
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS margin_percentage NUMERIC(5,2) DEFAULT 0;
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS free_zone BOOLEAN DEFAULT false;
ALTER TABLE invoices DISABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS invoice_charges (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  invoice_id BIGINT REFERENCES invoices(id) ON DELETE CASCADE,
  description TEXT,
  charge_type TEXT,
  quantity NUMERIC(10,2) DEFAULT 1,
  unit_price NUMERIC(12,2) DEFAULT 0,
  amount NUMERIC(12,2) DEFAULT 0,
  currency TEXT DEFAULT 'AED',
  exchange_rate NUMERIC(12,6) DEFAULT 1,
  amount_aed NUMERIC(12,2) DEFAULT 0,
  tax_status TEXT DEFAULT 'Excluded',
  created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE invoice_charges ADD COLUMN IF NOT EXISTS margin_pct NUMERIC(5,2) DEFAULT 0;
ALTER TABLE invoice_charges ADD COLUMN IF NOT EXISTS note TEXT;
ALTER TABLE invoice_charges ADD COLUMN IF NOT EXISTS currency TEXT DEFAULT 'AED';
ALTER TABLE invoice_charges ADD COLUMN IF NOT EXISTS exchange_rate NUMERIC(12,6) DEFAULT 1;
ALTER TABLE invoice_charges ADD COLUMN IF NOT EXISTS amount_aed NUMERIC(12,2) DEFAULT 0;
ALTER TABLE invoice_charges DISABLE ROW LEVEL SECURITY;

-- Monthly freight rates table
CREATE TABLE IF NOT EXISTS freight_rates (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rate_month TEXT NOT NULL,
  mode TEXT NOT NULL,
  rate_per_kg NUMERIC(12,6) DEFAULT 0,
  rate_per_cbm NUMERIC(12,6) DEFAULT 0,
  fuel_surcharge_pct NUMERIC(5,2) DEFAULT 0,
  currency TEXT DEFAULT 'AED',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(rate_month, mode)
);
ALTER TABLE freight_rates DISABLE ROW LEVEL SECURITY;

NOTIFY pgrst, 'reload schema';
