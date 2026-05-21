ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS created_by TEXT;
ALTER TABLE saved_clients ADD COLUMN IF NOT EXISTS created_by_role TEXT;
ALTER TABLE saved_carriers ADD COLUMN IF NOT EXISTS created_by TEXT;
ALTER TABLE saved_carriers ADD COLUMN IF NOT EXISTS created_by_role TEXT;
