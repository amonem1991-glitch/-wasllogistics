-- =============================================================
-- Wasl Logistics — Supabase Database Schema
-- =============================================================
-- Run this in the Supabase SQL Editor (supabase.com > SQL Editor)
-- =============================================================

-- 1. SHIPMENTS TABLE
CREATE TABLE shipments (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tracking_no   TEXT UNIQUE NOT NULL,          -- e.g. WASL-2026-84921
  origin        TEXT NOT NULL,                 -- e.g. "Dubai, UAE"
  destination   TEXT NOT NULL,                 -- e.g. "Hamburg, Germany"
  status        TEXT NOT NULL DEFAULT 'Booked', -- Booked, Picked Up, In Transit, Customs, Delivered
  mode          TEXT NOT NULL,                 -- Air, Ocean, Ground
  description   TEXT,                          -- cargo description
  pieces        INT DEFAULT 1,
  weight_kg     NUMERIC(8,1),
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- 2. TRACKING EVENTS TABLE (timeline for each shipment)
CREATE TABLE tracking_events (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  shipment_id   BIGINT REFERENCES shipments(id) ON DELETE CASCADE,
  event         TEXT NOT NULL,                 -- e.g. "Departed from Dubai Hub"
  location      TEXT,                          -- e.g. "Jebel Ali Free Zone, Dubai"
  event_time    TIMESTAMPTZ NOT NULL,
  is_current    BOOLEAN DEFAULT FALSE,         -- marks the latest event
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- 3. SAMPLE DATA (optional — for testing)
INSERT INTO shipments (tracking_no, origin, destination, status, mode, description, pieces, weight_kg)
VALUES
  ('WASL-2026-84921', 'Dubai, UAE', 'Hamburg, Germany', 'In Transit', 'Ocean', 'Electronics & components', 4, 1200.5),
  ('WASL-2026-10344', 'Dubai, UAE', 'Shanghai, China', 'Customs', 'Air', 'Medical supplies', 2, 340.0),
  ('WASL-2026-55782', 'Dubai, UAE', 'London, UK', 'Delivered', 'Air', 'Automotive parts', 8, 890.0);

INSERT INTO tracking_events (shipment_id, event, location, event_time, is_current)
VALUES
  -- Events for WASL-2026-84921 (shipment id 1)
  (1, 'Booking Confirmed', 'Online — Wasl Portal', '2026-05-18 11:00:00+04', FALSE),
  (1, 'Shipment Picked Up', 'Dubai Industrial City', '2026-05-19 16:45:00+04', FALSE),
  (1, 'Customs Clearance Completed', 'Dubai Customs — Export', '2026-05-20 09:15:00+04', FALSE),
  (1, 'Departed from Dubai Hub', 'Jebel Ali Free Zone, Dubai', '2026-05-20 14:30:00+04', TRUE),
  -- Events for WASL-2026-10344 (shipment id 2)
  (2, 'Booking Confirmed', 'Online — Wasl Portal', '2026-05-17 10:00:00+04', FALSE),
  (2, 'Shipment Picked Up', 'Abu Dhabi Industrial Area', '2026-05-18 08:30:00+04', FALSE),
  (2, 'Arrived at Dubai Airport', 'DXB Cargo Terminal', '2026-05-19 06:00:00+04', FALSE),
  (2, 'Customs Clearance in Progress', 'Shanghai Pudong Airport', '2026-05-20 22:00:00+08', TRUE),
  -- Events for WASL-2026-55782 (shipment id 3)
  (3, 'Booking Confirmed', 'Online — Wasl Portal', '2026-05-14 09:00:00+04', FALSE),
  (3, 'Shipment Picked Up', 'Jebel Ali Free Zone, Dubai', '2026-05-15 11:00:00+04', FALSE),
  (3, 'Departed from Dubai', 'DXB Cargo Terminal', '2026-05-16 02:00:00+04', FALSE),
  (3, 'Arrived at London Heathrow', 'LHR Cargo Centre', '2026-05-16 14:00:00+01', FALSE),
  (3, 'Customs Cleared', 'London Heathrow', '2026-05-17 10:00:00+01', FALSE),
  (3, 'Delivered', 'London, UK', '2026-05-18 15:30:00+01', TRUE);

-- 4. HELPER VIEW (optional — for the admin panel)
CREATE VIEW shipment_summary AS
SELECT
  s.tracking_no,
  s.origin,
  s.destination,
  s.status,
  s.mode,
  s.created_at,
  COUNT(te.id) AS event_count
FROM shipments s
LEFT JOIN tracking_events te ON te.shipment_id = s.id
GROUP BY s.id
ORDER BY s.created_at DESC;
