-- =============================================================
-- Wasl Logistics — Schema Migration: v2 (extended fields)
-- =============================================================
-- Run this in Supabase SQL Editor after the base schema.sql
-- =============================================================

-- 1. Add new columns to shipments table
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS hawb              TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS mawb              TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS carrier           TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS origin_country    TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS origin_city       TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS dest_country      TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS dest_city         TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS client_code       TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS client_name       TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS goods_type        TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS package_type      TEXT;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS package_count     INT DEFAULT 0;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS dimensions        JSONB DEFAULT '[]';
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS volume_cbm        NUMERIC(10,4);
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS chargeable_weight_kg NUMERIC(10,2);
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shipments' AND column_name='weight_kg') THEN
    ALTER TABLE shipments RENAME COLUMN weight_kg TO actual_weight_kg;
  END IF;
END $$;

-- 2. Update sample data with new fields
UPDATE shipments SET
  hawb = 'HAWB-84921-01',
  mawb = 'MAWB-2026-OCEAN-449',
  carrier = 'Maersk Line',
  origin_country = 'United Arab Emirates',
  origin_city = 'Dubai',
  dest_country = 'Germany',
  dest_city = 'Hamburg',
  client_code = 'ELEC-001',
  client_name = 'Electronics & Components Trading LLC',
  goods_type = 'Electronics',
  package_type = 'Pallet',
  package_count = 4,
  dimensions = '[{"length":120,"width":100,"height":80,"quantity":4}]',
  volume_cbm = 38.4,
  chargeable_weight_kg = 1200.5
WHERE tracking_no = 'WASL-2026-84921';

UPDATE shipments SET
  hawb = 'HAWB-10344-01',
  mawb = 'MAWB-2026-AIR-182',
  carrier = 'Emirates SkyCargo',
  origin_country = 'United Arab Emirates',
  origin_city = 'Dubai',
  dest_country = 'China',
  dest_city = 'Shanghai',
  client_code = 'MED-001',
  client_name = 'MedSupply Global FZE',
  goods_type = 'Medical Supplies',
  package_type = 'Carton',
  package_count = 2,
  dimensions = '[{"length":60,"width":40,"height":30,"quantity":2}]',
  volume_cbm = 0.144,
  chargeable_weight_kg = 340.0
WHERE tracking_no = 'WASL-2026-10344';

UPDATE shipments SET
  hawb = 'HAWB-55782-01',
  mawb = 'MAWB-2026-AIR-183',
  carrier = 'British Airways World Cargo',
  origin_country = 'United Arab Emirates',
  origin_city = 'Dubai',
  dest_country = 'United Kingdom',
  dest_city = 'London',
  client_code = 'AUTO-001',
  client_name = 'AutoParts Trading LLC',
  goods_type = 'Automotive Parts',
  package_type = 'Carton',
  package_count = 8,
  dimensions = '[{"length":80,"width":60,"height":40,"quantity":8}]',
  volume_cbm = 1.536,
  chargeable_weight_kg = 890.0
WHERE tracking_no = 'WASL-2026-55782';
