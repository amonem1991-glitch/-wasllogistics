/**
 * Wasl Logistics — Supabase Client
 * ===================================
 * HOW TO ACTIVATE:
 * 1. Go to https://supabase.com → New Project
 * 2. Copy your URL and Anon Key from Settings > API
 * 3. Paste them below
 * 4. Run the schema from database/schema.sql in Supabase SQL Editor
 * 5. Done — tracking page now reads from your live database!
 */

// ===== PASTE YOUR SUPABASE CREDENTIALS HERE =====
var SUPABASE_URL = 'https://rhtqxerxdphhrlsalqsp.supabase.co';
var SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJodHF4ZXJ4ZHBoaHJsc2FscXNwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkyODgyMzMsImV4cCI6MjA5NDg2NDIzM30.SKqkI38ZkrPYDLytw4s3tQ5CiIi59UaaPxlyg468kxo';
// =================================================

// Mock data — works immediately without Supabase
var VOL_FT_MULT = 35.315; // 1 m³ = 35.315 ft³
var KG_TO_LB = 2.20462;

/** Display a port/airport value — for Air mode show just the code */
function displayPort(val, mode) {
  if (!val) return '—';
  if (mode === 'Air') {
    var m = val.match(/\(([A-Z0-9]{3,4})\)/);
    if (m) return m[1];
  }
  return val.replace(/\s*\((?:Sea|Air)\)\s*$/, '').trim();
}

var MOCK_SHIPMENTS = {
  'EG260515001': {
    tracking_no: 'EG260515001',
    hawb: 'EG260515001',
    mawb: '160-11156342',
    origin: 'Cairo, Egypt',
    origin_code: 'CAI',
    destination: 'Hamburg, Germany',
    destination_code: 'HAM',
    status: 'On Hand at Destination',
    mode: 'Ocean',
    carrier: 'MSC Mediterranean Shipping Co.',
    port_of_loading: 'Damietta Port, Egypt',
    port_of_loading_code: 'DAM',
    port_of_discharge: 'Port of Hamburg, Germany',
    port_of_discharge_code: 'HAM',
    po_ref: 'PO502032106',
    shipper_ref: 'CAI-HAM',
    consignee_ref: '6900039433',
    pickup_estimated: '2026-05-10',
    pickup_actual: '2026-05-12',
    etd: '2026-05-14',
    atd: '2026-05-15',
    eta: '2026-05-28',
    ata: '2026-05-27',
    pallets: [
      { count: 3, length: 120, width: 100, height: 120, unit: 'cm' },
    ],
    cartons: [
      { count: 6, length: 24, width: 17, height: 33, unit: 'cm' },
      { count: 1, length: 44, width: 42, height: 47, unit: 'cm' },
      { count: 11, length: 36, width: 23, height: 50, unit: 'cm' },
    ],
    actual_weight_kg: 64,
    chargeable_weight_kg: 72,
    volume_cbm: 0.62,
    freight_terms: 'Prepaid',
    goods_type: 'Electronic Components',
    routing: {
      pickup: { city: 'Cairo', country: 'Egypt', date_act: '2026-05-12' },
      departure: { port: 'Damietta Port', city: 'Damietta', country: 'Egypt', code: 'DAM', date_act: '2026-05-15', date_est: '2026-05-14' },
      arrival: { port: 'Port of Hamburg', city: 'Hamburg', country: 'Germany', code: 'HAM', date_act: '2026-05-27', date_est: '2026-05-28' },
      vessel: 'MSC AURORA',
      voyage: 'MSC-2026-07E',
    },
    milestones: [
      { label: 'Freight Received', est: '2026-05-10', act: '2026-05-12', done: true },
      { label: 'On Hand at Origin', est: '2026-05-14', act: '2026-05-15', done: true },
      { label: 'On Hand at Destination', est: '2026-05-28', act: '2026-05-27', done: true },
      { label: 'Cargo Release', est: '2026-05-30', act: null, done: false },
      { label: 'Delivered', est: null, act: null, done: false },
    ],
    steps: [
      { event: 'Received from vessel', location: 'Hamburg', location_code: 'HAM', act: '2026-05-28 02:45', est: null },
      { event: 'Actual Time of Arrival', location: 'Hamburg', location_code: 'HAM', act: '2026-05-27 20:41', est: '2026-05-27 20:35' },
      { event: 'Container discharge from vessel', location: 'Damietta', location_code: 'DAM', act: '2026-05-15 04:15', est: null },
      { event: 'Freight checked in at port', location: 'Damietta', location_code: 'DAM', act: '2026-05-14 22:00', est: null },
      { event: 'Goods Received in Warehouse', location: 'Damietta', location_code: 'DAM', act: '2026-05-12 09:15', est: null },
      { event: 'Booking Received from Customer', location: 'Cairo', location_code: 'CAI', act: '2026-05-08 11:00', est: null },
    ],
    delivery_date: null,
    vehicle_id: null,
    driver_id: null,
    gps_link: null,
    delivery_address: null,
    delivery_lat: null,
    delivery_lng: null
  },
  'AE260518001': {
    tracking_no: 'AE260518001',
    hawb: 'AE260518001',
    mawb: 'MSC-84921-2026',
    origin: 'Dubai, UAE',
    origin_code: 'DXB',
    destination: 'Hamburg, Germany',
    destination_code: 'HAM',
    status: 'On Hand at Destination',
    mode: 'Ocean',
    carrier: 'MSC Mediterranean Shipping Co.',
    port_of_loading: 'Jebel Ali Port, Dubai',
    port_of_loading_code: 'JEA',
    port_of_discharge: 'Port of Hamburg, Germany',
    port_of_discharge_code: 'HAM',
    po_ref: 'PO-DXB-7712',
    shipper_ref: 'DXB-HAM',
    consignee_ref: 'CNS-44921',
    pickup_estimated: '2026-05-18',
    pickup_actual: '2026-05-19',
    etd: '2026-05-20',
    atd: '2026-05-20',
    eta: '2026-06-02',
    ata: '2026-06-01',
    pallets: [
      { count: 6, length: 110, width: 110, height: 130, unit: 'cm' },
    ],
    cartons: [],
    actual_weight_kg: 4200,
    chargeable_weight_kg: 4500,
    volume_cbm: 12.5,
    freight_terms: 'Collect',
    goods_type: 'Automotive Parts',
    routing: {
      pickup: { city: 'Dubai', country: 'UAE', date_act: '2026-05-19' },
      departure: { port: 'Jebel Ali Port', city: 'Dubai', country: 'UAE', code: 'JEA', date_act: '2026-05-20', date_est: '2026-05-20' },
      arrival: { port: 'Port of Hamburg', city: 'Hamburg', country: 'Germany', code: 'HAM', date_act: '2026-06-01', date_est: '2026-06-02' },
      vessel: 'MSC DIANA',
      voyage: 'MSC-2026-12W',
    },
    milestones: [
      { label: 'Freight Received', est: '2026-05-18', act: '2026-05-19', done: true },
      { label: 'On Hand at Origin', est: '2026-05-20', act: '2026-05-20', done: true },
      { label: 'On Hand at Destination', est: '2026-06-02', act: '2026-06-01', done: true },
      { label: 'Cargo Release', est: '2026-06-03', act: null, done: false },
      { label: 'Delivered', est: null, act: null, done: false },
    ],
    steps: [
      { event: 'Received from vessel', location: 'Hamburg', location_code: 'HAM', act: '2026-06-01 06:30', est: null },
      { event: 'Actual Time of Arrival', location: 'Hamburg', location_code: 'HAM', act: '2026-06-01 04:00', est: '2026-06-02 12:00' },
      { event: 'Container discharge from vessel', location: 'Jebel Ali', location_code: 'JEA', act: '2026-05-20 14:30', est: null },
      { event: 'Freight checked in at port', location: 'Jebel Ali', location_code: 'JEA', act: '2026-05-20 09:15', est: null },
      { event: 'Goods Received in Warehouse', location: 'Dubai', location_code: 'DXB', act: '2026-05-19 16:45', est: null },
      { event: 'Booking Received from Customer', location: 'Dubai', location_code: 'DXB', act: '2026-05-18 11:00', est: null },
    ],
    delivery_date: null,
    vehicle_id: null,
    driver_id: null,
    gps_link: null,
    delivery_address: null,
    delivery_lat: null,
    delivery_lng: null
  },
  'AE260519001': {
    tracking_no: 'AE260519001',
    hawb: 'AE260519001',
    mawb: 'EK-10344-2026',
    origin: 'Dubai, UAE',
    origin_code: 'DXB',
    destination: 'Shanghai, China',
    destination_code: 'PVG',
    status: 'Cargo Release',
    mode: 'Air',
    carrier: 'Emirates SkyCargo',
    port_of_loading: 'Dubai International Airport (DXB)',
    port_of_loading_code: 'DXB',
    port_of_discharge: 'Shanghai Pudong Airport (PVG)',
    port_of_discharge_code: 'PVG',
    po_ref: 'PO-SH-3341',
    shipper_ref: 'DXB-PVG',
    consignee_ref: 'CNS-88217',
    pickup_estimated: '2026-05-17',
    pickup_actual: '2026-05-18',
    etd: '2026-05-19',
    atd: '2026-05-19',
    eta: '2026-05-20',
    ata: '2026-05-20',
    pallets: [
      { count: 2, length: 100, width: 80, height: 110, unit: 'cm' },
    ],
    cartons: [
      { count: 12, length: 40, width: 30, height: 30, unit: 'cm' },
    ],
    actual_weight_kg: 340,
    chargeable_weight_kg: 380,
    volume_cbm: 2.1,
    freight_terms: 'Prepaid',
    goods_type: 'Consumer Electronics',
    routing: {
      pickup: { city: 'Abu Dhabi', country: 'UAE', date_act: '2026-05-18' },
      departure: { port: 'Dubai International Airport', city: 'Dubai', country: 'UAE', code: 'DXB', date_act: '2026-05-19', date_est: '2026-05-19' },
      arrival: { port: 'Shanghai Pudong Airport', city: 'Shanghai', country: 'China', code: 'PVG', date_act: '2026-05-20', date_est: '2026-05-20' },
      flight: 'EK 302',
      carrier: 'Emirates SkyCargo',
    },
    milestones: [
      { label: 'Freight Received', est: '2026-05-17', act: '2026-05-18', done: true },
      { label: 'On Hand at Origin', est: '2026-05-19', act: '2026-05-19', done: true },
      { label: 'On Hand at Destination', est: '2026-05-20', act: '2026-05-20', done: true },
      { label: 'Cargo Release', est: '2026-05-21', act: null, done: true },
      { label: 'Delivered', est: null, act: null, done: false },
    ],
    steps: [
      { event: 'Customs clearance completed', location: 'Shanghai', location_code: 'PVG', act: '2026-05-21 10:30', est: null },
      { event: 'Received from flight', location: 'Shanghai', location_code: 'PVG', act: '2026-05-20 22:00', est: null },
      { event: 'Actual Time of Arrival', location: 'Shanghai', location_code: 'PVG', act: '2026-05-20 20:00', est: '2026-05-20 21:00' },
      { event: 'Flight departed', location: 'Dubai', location_code: 'DXB', act: '2026-05-19 06:00', est: '2026-05-19 06:00' },
      { event: 'Freight checked in at airport', location: 'Dubai', location_code: 'DXB', act: '2026-05-19 04:30', est: null },
      { event: 'Goods Received in Warehouse', location: 'Abu Dhabi', location_code: 'AUH', act: '2026-05-18 08:30', est: null },
      { event: 'Booking Received from Customer', location: 'Abu Dhabi', location_code: 'AUH', act: '2026-05-17 10:00', est: null },
    ]
  },
  'AE260520001': {
    tracking_no: 'AE260520001',
    hawb: 'AE260520001',
    mawb: 'BA-55782-2026',
    origin: 'Dubai, UAE',
    origin_code: 'DXB',
    destination: 'London, UK',
    destination_code: 'LHR',
    status: 'Delivered',
    mode: 'Air',
    carrier: 'British Airways World Cargo',
    port_of_loading: 'Dubai International Airport (DXB)',
    port_of_loading_code: 'DXB',
    port_of_discharge: 'London Heathrow Airport (LHR)',
    port_of_discharge_code: 'LHR',
    po_ref: 'PO-LON-9926',
    shipper_ref: 'DXB-LHR',
    consignee_ref: 'CNS-77123',
    pickup_estimated: '2026-05-14',
    pickup_actual: '2026-05-15',
    etd: '2026-05-16',
    atd: '2026-05-16',
    eta: '2026-05-16',
    ata: '2026-05-16',
    pallets: [
      { count: 4, length: 100, width: 120, height: 80, unit: 'cm' },
    ],
    cartons: [],
    actual_weight_kg: 880,
    chargeable_weight_kg: 950,
    volume_cbm: 3.8,
    freight_terms: 'Prepaid',
    goods_type: 'Pharmaceuticals',
    routing: {
      pickup: { city: 'Dubai', country: 'UAE', date_act: '2026-05-15' },
      departure: { port: 'Dubai International Airport', city: 'Dubai', country: 'UAE', code: 'DXB', date_act: '2026-05-16', date_est: '2026-05-16' },
      arrival: { port: 'London Heathrow Airport', city: 'London', country: 'UK', code: 'LHR', date_act: '2026-05-16', date_est: '2026-05-16' },
      flight: 'BA 106',
      carrier: 'British Airways World Cargo',
    },
    milestones: [
      { label: 'Freight Received', est: '2026-05-14', act: '2026-05-15', done: true },
      { label: 'On Hand at Origin', est: '2026-05-16', act: '2026-05-16', done: true },
      { label: 'On Hand at Destination', est: '2026-05-16', act: '2026-05-16', done: true },
      { label: 'Cargo Release', est: '2026-05-17', act: '2026-05-17', done: true },
      { label: 'Delivered', est: null, act: '2026-05-18', done: true },
    ],
    steps: [
      { event: 'Proof of Delivery received', location: 'London', location_code: 'LHR', act: '2026-05-18 15:30', est: null },
      { event: 'Delivered', location: 'London, UK', location_code: 'LHR', act: '2026-05-18 14:00', est: null },
      { event: 'Out for Delivery', location: 'London', location_code: 'LHR', act: '2026-05-17 10:00', est: null },
      { event: 'Customs clearance completed', location: 'London', location_code: 'LHR', act: '2026-05-17 08:00', est: null },
      { event: 'Received from flight', location: 'London', location_code: 'LHR', act: '2026-05-16 14:00', est: null },
      { event: 'Actual Time of Arrival', location: 'London', location_code: 'LHR', act: '2026-05-16 13:00', est: '2026-05-16 14:00' },
      { event: 'Flight departed', location: 'Dubai', location_code: 'DXB', act: '2026-05-16 06:00', est: '2026-05-16 06:00' },
      { event: 'Freight checked in at airport', location: 'Dubai', location_code: 'DXB', act: '2026-05-16 04:30', est: null },
      { event: 'Goods Received in Warehouse', location: 'Dubai', location_code: 'DXB', act: '2026-05-15 11:00', est: null },
      { event: 'Booking Received from Customer', location: 'Dubai', location_code: 'DXB', act: '2026-05-14 09:00', est: null },
    ]
  }
};

/** Fetch shipment data — uses Supabase if configured, otherwise mock data */
async function fetchShipment(trackingNo) {
  if (SUPABASE_URL && SUPABASE_ANON_KEY) {
    // ---- LIVE MODE (Supabase) ----
    try {
    const { createClient } = await import('https://esm.sh/@supabase/supabase-js');
    const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

    // Get shipment
    const { data: shipment } = await supabase
      .from('shipments')
      .select('*')
      .eq('tracking_no', trackingNo)
      .single();

    if (!shipment) return MOCK_SHIPMENTS[trackingNo] || null;

    // Get tracking events (ascending = chronological for steps timeline)
    const { data: events } = await supabase
      .from('tracking_events')
      .select('*')
      .eq('shipment_id', shipment.id)
      .order('event_time', { ascending: true });

    var pickupEst = shipment.pickup_estimated;
    var pickupAct = shipment.pickup_actual;
    var etd = shipment.etd, atd = shipment.atd, eta = shipment.eta, ata = shipment.ata;
    var status = (shipment.status || '').toLowerCase();
    var mode = shipment.mode;

    function addDays(d, n) {
      if (!d) return null;
      var dt = new Date(d);
      if (isNaN(dt.getTime())) return null;
      dt.setDate(dt.getDate() + n);
      return dt.toISOString().slice(0, 10);
    }

    function mkMilestones() {
      var arrival = ata || eta;
      var cargoDays = mode === 'Ocean' ? 3 : 2;
      var cargoEst = arrival ? addDays(arrival, cargoDays) : null;
      var ms = [
        { label: 'Freight Received', est: pickupEst, act: pickupAct, done: !!pickupAct },
        { label: 'On Hand at Origin', est: etd, act: atd, done: !!atd },
        { label: 'On Hand at Destination', est: eta, act: ata, done: !!ata },
        { label: 'Cargo Release', est: cargoEst, act: null, done: status === 'delivered' || status === 'cargo release' || status === 'customs' },
        { label: 'Delivered', est: null, act: null, done: status === 'delivered' },
      ];
      // Mark current: find first undone
      var found = false;
      for (var i = 0; i < ms.length; i++) {
        if (!ms[i].done && !found) { ms[i].current = true; found = true; }
      }
      return ms;
    }

    return {
      tracking_no: shipment.tracking_no,
      hawb: shipment.hawb,
      mawb: shipment.mawb,
      origin: shipment.origin_city ? shipment.origin_city + ', ' + (shipment.origin_country || '') : shipment.origin,
      origin_code: shipment.origin_code || '',
      destination: shipment.dest_city ? shipment.dest_city + ', ' + (shipment.dest_country || '') : shipment.destination,
      destination_code: shipment.destination_code || '',
      status: shipment.status,
      mode: shipment.mode,
      carrier: shipment.carrier,
      port_of_loading: shipment.port_of_loading,
      port_of_loading_code: shipment.port_of_loading_code || '',
      port_of_discharge: shipment.port_of_discharge,
      port_of_discharge_code: shipment.port_of_discharge_code || '',
      po_ref: shipment.po_ref || '',
      shipper_ref: shipment.shipper_ref || '',
      consignee_ref: shipment.consignee_ref || '',
      client_name: shipment.client_name,
      client_code: shipment.client_code,
      goods_type: shipment.goods_type,
      package_type: shipment.package_type,
      package_count: shipment.package_count,
      dimensions: shipment.dimensions,
      volume_cbm: shipment.volume_cbm,
      chargeable_weight_kg: shipment.chargeable_weight_kg,
      actual_weight_kg: shipment.actual_weight_kg,
      freight_terms: shipment.freight_terms,
      freight_payment: shipment.freight_payment,
      etd: etd, atd: atd, eta: eta, ata: ata,
      pickup_estimated: pickupEst, pickup_actual: pickupAct,
      milestones: mkMilestones(),
      steps: (events || []).map(function(e) { return { event: e.event, location: e.location || '', location_code: e.location_code || '', act: e.event_time || e.time || '', est: e.estimated_time || '' }; }),
      events: (events || []).map(e => ({
        event: e.event,
        location: e.location,
        time: new Date(e.event_time).toLocaleString('en-US', {
          month: 'short', day: 'numeric', year: 'numeric',
          hour: '2-digit', minute: '2-digit'
        }),
        current: e.is_current
      })),
      delivery_date: shipment.delivery_date || null,
      vehicle_id: shipment.vehicle_id || null,
      driver_id: shipment.driver_id || null,
      gps_link: shipment.gps_link || null,
      delivery_address: shipment.delivery_address || null,
      delivery_lat: shipment.delivery_lat || null,
      delivery_lng: shipment.delivery_lng || null
    };
    } catch (e) { return MOCK_SHIPMENTS[trackingNo] || null; }
  }

  // ---- DEMO MODE (mock data) ----
  return MOCK_SHIPMENTS[trackingNo] || null;
}

async function fetchVehiclePlate(vehicleId) {
  if (!SUPABASE_URL || !SUPABASE_ANON_KEY || !vehicleId) return '—';
  try {
    var r = await fetch(SUPABASE_URL + '/rest/v1/fleet_vehicles?select=plate&id=eq.' + vehicleId + '&limit=1', {
      headers: { 'apikey': SUPABASE_ANON_KEY, 'Authorization': 'Bearer ' + SUPABASE_ANON_KEY }
    });
    var data = await r.json();
    return (Array.isArray(data) && data.length) ? data[0].plate : '—';
  } catch(e) { return '—'; }
}

async function fetchDriverName(driverId) {
  if (!SUPABASE_URL || !SUPABASE_ANON_KEY || !driverId) return '—';
  try {
    var r = await fetch(SUPABASE_URL + '/rest/v1/fleet_drivers?select=name&id=eq.' + driverId + '&limit=1', {
      headers: { 'apikey': SUPABASE_ANON_KEY, 'Authorization': 'Bearer ' + SUPABASE_ANON_KEY }
    });
    var data = await r.json();
    return (Array.isArray(data) && data.length) ? data[0].name : '—';
  } catch(e) { return '—'; }
}

/** Render timeline in the tracking page */
function renderTimeline(shipment, showClientInfo) {
  var result = document.getElementById('track-result');
  if (!shipment) {
    result.innerHTML = '<p style="padding:24px;text-align:center;color:#ef4444;">No shipment found with that tracking number.</p>';
    result.classList.add('visible');
    return;
  }

  function esc(s) { return String(s || '').replace(/[&<>"']/g, function(m) { return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]; }); }

  function fmtDate(d) {
    if (!d) return '—';
    var dt = new Date(d);
    if (isNaN(dt.getTime())) return d;
    return dt.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' });
  }

  function fmtDateTime(d) {
    if (!d) return '—';
    var dt = new Date(d);
    if (isNaN(dt.getTime())) return d;
    return dt.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) + ' ' +
           dt.toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' });
  }

  // ── 1. Reference Header ──
  var refHtml =
    '<div class="tr-header">' +
      '<div class="tr-refs">' +
        '<div class="tr-ref-row"><span class="tr-ref-lbl">HouseBill Num.:</span><span class="tr-ref-val">' + esc(shipment.tracking_no || shipment.hawb) + '</span></div>' +
        '<div class="tr-ref-row"><span class="tr-ref-lbl">MasterBill Num.:</span><span class="tr-ref-val">' + esc(shipment.mawb || '—') + '</span></div>' +
        '<div class="tr-ref-row"><span class="tr-ref-lbl">Shipment Ref:</span><span class="tr-ref-val">' + esc(shipment.shipper_ref || shipment.po_ref || '—') + '</span></div>' +
      '</div>' +
      '<div class="tr-status">' +
        '<div class="tr-status-lbl">' + esc(shipment.status) + '</div>' +
        '<div class="tr-status-sub">' + esc(shipment.mode) + '</div>' +
      '</div>' +
    '</div>';

  // ── 2. Origin → Destination ──
  var originCode = shipment.origin_code || shipment.port_of_loading_code || '';
  var destCode = shipment.destination_code || shipment.port_of_discharge_code || '';
  var originCity = (shipment.origin || '').split(',')[0];
  var destCity = (shipment.destination || '').split(',')[0];

  var routeHtml =
    '<div class="tr-route">' +
      '<div class="tr-route-viz">' +
        '<div class="tr-route-end">' +
          '<div class="tr-code origin">' + esc(originCode) + '</div>' +
          '<div class="tr-city">' + esc(originCity) + '</div>' +
          '<div class="tr-country">' + esc((shipment.origin || '').split(',')[1] || '') + '</div>' +
        '</div>' +
        '<div class="tr-route-line">' +
          '<div class="tr-bar"></div>' +
          '<div class="tr-icon">' + (shipment.mode === 'Ocean' ? '&#9875;' : '&#9992;') + '</div>' +
        '</div>' +
        '<div class="tr-route-end">' +
          '<div class="tr-code dest">' + esc(destCode) + '</div>' +
          '<div class="tr-city">' + esc(destCity) + '</div>' +
          '<div class="tr-country">' + esc((shipment.destination || '').split(',')[1] || '') + '</div>' +
        '</div>' +
      '</div>' +
    '</div>';

  // ── 3. Milestone Progress Bar ──
  var ms = shipment.milestones || [];
  var doneCount = 0;
  for (var mi = 0; mi < ms.length; mi++) { if (ms[mi].done) doneCount++; }
  var pct = ms.length > 0 ? Math.round((doneCount / ms.length) * 100) : 0;

  var msHtml =
    '<div class="tr-ms-bar-wrap">' +
      '<div class="tr-ms-pct">' +
        '<div class="tr-ms-pct-fill" style="width:' + pct + '%"></div>' +
      '</div>' +
      '<div class="tr-ms-dots">';
  for (var mi = 0; mi < ms.length; mi++) {
    var m = ms[mi];
    var mc = 'tr-ms-dot';
    if (m.done) mc += ' done';
    else if (mi === doneCount) mc += ' current';
    msHtml +=
      '<div class="tr-ms-item">' +
        '<div class="' + mc + '">' + (m.done ? '&#10003;' : (mi === doneCount ? '&#9679;' : '&#9675;')) + '</div>' +
        '<div class="tr-ms-lbl">' + esc(m.label) + '</div>' +
        (m.act ? '<div class="tr-ms-act">' + fmtDate(m.act) + '</div>' : '') +
        (m.est && !m.act ? '<div class="tr-ms-est">Est: ' + fmtDate(m.est) + '</div>' : '') +
      '</div>';
  }
  msHtml += '</div></div>';

  // ── 4. Cargo Details ──
  var cargoHtml = '<div class="tr-section"><div class="tr-sec-title">Cargo Details</div><div class="tr-cargo">';

  // Packages (consolidated pallets + cartons)
  var pkgParts = [];
  if (shipment.pallets && shipment.pallets.length) {
    for (var pi = 0; pi < shipment.pallets.length; pi++) {
      var pal = shipment.pallets[pi];
      pkgParts.push(pal.count + ' Packages ( ' + pal.length + ' * ' + pal.width + ' * ' + pal.height + ' )');
    }
  }
  if (shipment.cartons && shipment.cartons.length) {
    for (var ci = 0; ci < shipment.cartons.length; ci++) {
      var ct = shipment.cartons[ci];
      pkgParts.push(ct.count + ' Packages ( ' + ct.length + ' * ' + ct.width + ' * ' + ct.height + ' )');
    }
  }
  if (pkgParts.length) {
    cargoHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Packages:</span>' +
      '<span class="tr-cargo-val">' + pkgParts.join('<br>') + '</span></div>';
  }

  // Volume
  var volFt = shipment.volume_cbm ? (shipment.volume_cbm * 35.315).toFixed(2) : '';
  cargoHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Volume:</span>' +
    '<span class="tr-cargo-val">' + (shipment.volume_cbm ? shipment.volume_cbm + ' m³' : '') + (volFt ? ' / ' + volFt + ' ft³' : '') + '</span></div>';

  // Weights
  var grossLb = shipment.actual_weight_kg ? (shipment.actual_weight_kg * 2.20462).toFixed(1) : '';
  cargoHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Gross Weight:</span>' +
    '<span class="tr-cargo-val">' + (shipment.actual_weight_kg ? shipment.actual_weight_kg + ' KG' : '') + (grossLb ? ' / ' + grossLb + ' LB' : '') + '</span></div>';

  var chgLb = shipment.chargeable_weight_kg ? (shipment.chargeable_weight_kg * 2.20462).toFixed(1) : '';
  cargoHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Chargeable Weight:</span>' +
    '<span class="tr-cargo-val">' + (shipment.chargeable_weight_kg ? shipment.chargeable_weight_kg + ' KG' : '') + (chgLb ? ' / ' + chgLb + ' LB' : '') + '</span></div>';

  // Goods type
  cargoHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Type of Cargo:</span>' +
    '<span class="tr-cargo-val">' + esc(shipment.goods_type || '—') + '</span></div>';

    // Freight terms
    var ftParts = [];
    if (shipment.freight_terms) ftParts.push(shipment.freight_terms);
    if (shipment.freight_payment) ftParts.push(shipment.freight_payment);
    cargoHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Freight Terms:</span>' +
      '<span class="tr-cargo-val">' + esc(ftParts.length ? ftParts.join(' / ') : '—') + '</span></div>';

  cargoHtml += '</div></div>';

  // ── 5. Origin / Destination Row ──
  var odHtml =
    '<div class="tr-section"><div class="tr-sec-title">Origin & Destination</div>' +
    '<div class="tr-od">' +
      '<div class="tr-od-side">' +
        '<div class="tr-od-code">' + esc(originCode) + '</div>' +
        '<div class="tr-od-city">' + esc(originCity) + '</div>' +
        '<div class="tr-od-country">' + esc((shipment.origin || '').split(',')[1] || '') + '</div>' +
        (shipment.port_of_loading ? '<div class="tr-od-port">' + esc(displayPort(shipment.port_of_loading, shipment.mode)) + '</div>' : '') +
      '</div>' +
      '<div class="tr-od-arrow">&#8594;</div>' +
      '<div class="tr-od-side">' +
        '<div class="tr-od-code dest">' + esc(destCode) + '</div>' +
        '<div class="tr-od-city">' + esc(destCity) + '</div>' +
        '<div class="tr-od-country">' + esc((shipment.destination || '').split(',')[1] || '') + '</div>' +
        (shipment.port_of_discharge ? '<div class="tr-od-port">' + esc(displayPort(shipment.port_of_discharge, shipment.mode)) + '</div>' : '') +
      '</div>' +
    '</div></div>';

  // ── 6. Routing & Milestones ──
  var routing = shipment.routing || {};
  var rHtml = '<div class="tr-section"><div class="tr-sec-title">Routing & Milestones</div><div class="tr-routing">';

  // Find which steps are done to connect the line
  var routingSteps = [
    { label: 'Pick Up', city: routing.pickup?.city || '', country: routing.pickup?.country || '', date_act: routing.pickup?.date_act || shipment.pickup_actual, done: !!routing.pickup?.date_act || !!shipment.pickup_actual },
    { label: 'Departure', port: routing.departure?.port || shipment.port_of_loading || '', city: routing.departure?.city || '', country: routing.departure?.country || '', code: routing.departure?.code || '', date_act: routing.departure?.date_act || shipment.atd, date_est: routing.departure?.date_est || shipment.etd, done: !!routing.departure?.date_act || !!shipment.atd },
    { label: 'Arrival', port: routing.arrival?.port || shipment.port_of_discharge || '', city: routing.arrival?.city || '', country: routing.arrival?.country || '', code: routing.arrival?.code || '', date_act: routing.arrival?.date_act || shipment.ata, date_est: routing.arrival?.date_est || shipment.eta, done: !!routing.arrival?.date_act || !!shipment.ata },
    { label: 'Delivered', date_act: null, done: false },
  ];

  // Find first undone
  var firstUndone = routingSteps.length;
  for (var ri = 0; ri < routingSteps.length; ri++) { if (!routingSteps[ri].done) { firstUndone = ri; break; } }

  for (var ri = 0; ri < routingSteps.length; ri++) {
    var rs = routingSteps[ri];
    var rc = 'tr-r-step';
    if (rs.done) rc += ' done';
    else if (ri === firstUndone) rc += ' current';

    rHtml += '<div class="tr-r-line"><div class="' + rc + '">';
    if (ri < routingSteps.length - 1) {
      var lineCls = 'tr-r-conn';
      if (rs.done) lineCls += ' done';
      rHtml += '<div class="' + lineCls + '"></div>';
    }
    rHtml += '<div class="tr-r-dot">' + (rs.done ? '&#10003;' : (ri === firstUndone ? '&#9679;' : '&#9675;')) + '</div>';
    rHtml += '<div class="tr-r-body">';
    rHtml += '<div class="tr-r-label">' + esc(rs.label) + '</div>';
    if (rs.city) rHtml += '<div class="tr-r-city">' + esc(rs.city) + (rs.country ? ', ' + esc(rs.country) : '') + '</div>';
    if (rs.port) rHtml += '<div class="tr-r-port">' + esc(displayPort(rs.port, shipment.mode)) + '</div>';
    if (rs.date_act) rHtml += '<div class="tr-r-date-act">' + fmtDate(rs.date_act) + '</div>';
    if (rs.date_est && !rs.date_act) rHtml += '<div class="tr-r-date-est">Est: ' + fmtDate(rs.date_est) + '</div>';
    if (!rs.date_act && !rs.date_est) rHtml += '<div class="tr-r-pending">Pending</div>';
    rHtml += '</div></div></div>';
  }

  rHtml += '</div></div>';

  // ── 7. Shipment Steps Table ──
  var steps = shipment.steps || shipment.events || [];
  var lastIdx = steps.length - 1;
  var sHtml = '<div class="tr-section"><div class="tr-sec-title">Shipment Steps</div><div class="tr-steps">';
  var currentGroup = '';
  var groupOpen = false;
  for (var si = 0; si < steps.length; si++) {
    var s = steps[si];
    var loc = s.location_code || '';
    var actDisplay = s.act ? fmtDateTime(s.act) : '';
    var estDisplay = s.est ? fmtDateTime(s.est) : '';
    var isCurrent = si === lastIdx;

    var groupKey = loc || 'general';
    if (groupKey !== currentGroup) {
      if (groupOpen) sHtml += '</tbody></table>';
      sHtml += '<div class="tr-step-grp"><div class="tr-step-grp-title">' + esc(loc) + '</div>';
      sHtml += '<table class="tr-step-tbl"><tbody>';
      currentGroup = groupKey;
      groupOpen = true;
    }
    sHtml +=
      '<tr class="' + (isCurrent ? 'current' : '') + '">' +
        '<td class="tr-step-dot"><span></span></td>' +
        '<td class="tr-step-evt">' + esc(s.event) + '</td>' +
        '<td class="tr-step-act">' + (actDisplay ? '<span class="tr-tag-act">ACT</span>' + actDisplay : '') + '</td>' +
        '<td class="tr-step-est">' + (estDisplay ? '<span class="tr-tag-est">EST</span>' + estDisplay : '') + '</td>' +
      '</tr>';
  }
  if (groupOpen) sHtml += '</tbody></table></div>';
  sHtml += '</div></div>';

  // ── 8. Delivery Info ──
  var delHtml = '';
  if (shipment.delivery_date || shipment.vehicle_id || shipment.driver_id || shipment.gps_link) {
    delHtml = '<div class="tr-section"><div class="tr-sec-title">Delivery Status</div><div class="tr-delivery">';
    if (shipment.delivery_date) {
      delHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Delivery Date:</span><span class="tr-cargo-val">' + fmtDate(shipment.delivery_date) + '</span></div>';
    }
    if (shipment.vehicle_id) {
      delHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Assigned Vehicle:</span><span class="tr-cargo-val" id="tr-del-vehicle">Loading...</span></div>';
    }
    if (shipment.driver_id) {
      delHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Assigned Driver:</span><span class="tr-cargo-val" id="tr-del-driver">Loading...</span></div>';
    }
    if (shipment.gps_link) {
      delHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Live Tracking:</span><span class="tr-cargo-val"><a href="' + esc(shipment.gps_link) + '" target="_blank" rel="noopener" class="btn btn-sm btn-accent" style="text-decoration:none;">📍 View on Google Maps</a></span></div>';
    }
    if (shipment.delivery_address) {
      delHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Delivery Address:</span><span class="tr-cargo-val">' + esc(shipment.delivery_address) + '</span></div>';
    }
    if (shipment.delivery_lat && shipment.delivery_lng) {
      var mapsUrl = 'https://www.google.com/maps?q=' + shipment.delivery_lat + ',' + shipment.delivery_lng;
      delHtml += '<div class="tr-cargo-row"><span class="tr-cargo-lbl">Location:</span><span class="tr-cargo-val"><a href="' + mapsUrl + '" target="_blank" rel="noopener" style="color:#0891b2;text-decoration:none;">🗺️ View on Map</a></span></div>';
    }
    delHtml += '</div></div>';
  }

  result.innerHTML = refHtml + routeHtml + msHtml + cargoHtml + odHtml + rHtml + sHtml + delHtml;
  result.classList.add('visible');

  // Fetch vehicle/driver names async
  if (shipment.vehicle_id) {
    fetchVehiclePlate(shipment.vehicle_id).then(function(plate) {
      var el = document.getElementById('tr-del-vehicle');
      if (el) el.textContent = plate;
    });
  }
  if (shipment.driver_id) {
    fetchDriverName(shipment.driver_id).then(function(name) {
      var el = document.getElementById('tr-del-driver');
      if (el) el.textContent = name;
    });
  }
}
