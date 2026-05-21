ALTER TABLE shipments ADD COLUMN IF NOT EXISTS port_of_loading TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS port_of_discharge TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS freight_terms TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS freight_payment TEXT;
