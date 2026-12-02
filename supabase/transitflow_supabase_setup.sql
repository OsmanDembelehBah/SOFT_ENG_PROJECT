-- ============================================================================
-- TRANSITFLOW SL: Commercial Motorcycle Union Management & Compliance System
-- Target: Urban Centres across Sierra Leone (Freetown, Lumley, Kissy, Wellington)
-- Supabase PostgreSQL Schema: 15 Tables, Triggers, RLS Policies & Payment RPC
-- ============================================================================

-- 1. Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- TABLE 1: profiles
-- User profiles (Riders, Administrators, Safety Inspectors, Union Executives)
-- Decoupled primary key with optional auth_user_id link to auth.users
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL,
    username TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    phone_number TEXT,
    role TEXT NOT NULL CHECK (role IN ('rider', 'admin', 'inspector', 'executive')),
    avatar_url TEXT,
    auth_provider TEXT NOT NULL DEFAULT 'email',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_username ON public.profiles(username);

-- ============================================================================
-- TABLE 2: station_zones
-- Freetown Okada Union Station Zones & Operating Terminals
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.station_zones (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    zone_code TEXT UNIQUE NOT NULL,
    name TEXT UNIQUE NOT NULL,
    district TEXT NOT NULL DEFAULT 'Western Area Urban',
    city TEXT NOT NULL DEFAULT 'Freetown',
    coordinator_name TEXT NOT NULL,
    phone_contact TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_station_zones_code ON public.station_zones(zone_code);

-- ============================================================================
-- TABLE 3: bike_types
-- Approved Commercial Motorcycle Types & Fleet Photo Catalog
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.bike_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug TEXT UNIQUE NOT NULL,
    type_name TEXT NOT NULL,
    make TEXT NOT NULL,
    model TEXT NOT NULL,
    engine_spec TEXT NOT NULL,
    seat_capacity TEXT NOT NULL,
    typical_color TEXT NOT NULL DEFAULT 'Red',
    description TEXT,
    image_url TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bike_types_slug ON public.bike_types(slug);

-- ============================================================================
-- TABLE 4: riders
-- Registered Okada Commercial Motorcycle Riders
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.riders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rider_code TEXT UNIQUE NOT NULL, -- e.g. R001, R002, R003
    profile_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    full_name TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    license_number TEXT UNIQUE NOT NULL,
    zone_id UUID NOT NULL REFERENCES public.station_zones(id) ON DELETE RESTRICT,
    avatar_url TEXT,
    emergency_contact_name TEXT,
    emergency_contact_phone TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'SUSPENDED', 'INACTIVE')),
    registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_riders_rider_code ON public.riders(rider_code);
CREATE INDEX IF NOT EXISTS idx_riders_license ON public.riders(license_number);
CREATE INDEX IF NOT EXISTS idx_riders_zone_id ON public.riders(zone_id);

-- ============================================================================
-- TABLE 5: bikes
-- Commercial Motorcycles (Okadas) linked to Riders
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.bikes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plate_number TEXT UNIQUE NOT NULL, -- e.g. BKE-101, BKE-202
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE CASCADE,
    zone_id UUID REFERENCES public.station_zones(id) ON DELETE SET NULL,
    make TEXT NOT NULL DEFAULT 'Bajaj',
    model TEXT NOT NULL, -- e.g. 'Bajaj Boxer 150', 'TVS Star HLX'
    bike_type TEXT NOT NULL DEFAULT 'Standard Commuter',
    color TEXT NOT NULL DEFAULT 'Red',
    manufacture_year INT NOT NULL DEFAULT 2023,
    chassis_number TEXT,
    image_url TEXT,
    inspection_status TEXT NOT NULL DEFAULT 'PENDING' CHECK (inspection_status IN ('PENDING', 'PASSED', 'FLAGGED')),
    is_inspected BOOLEAN NOT NULL DEFAULT FALSE,
    total_dues_paid NUMERIC(14,2) NOT NULL DEFAULT 0.00 CHECK (total_dues_paid >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bikes_plate ON public.bikes(plate_number);
CREATE INDEX IF NOT EXISTS idx_bikes_rider_id ON public.bikes(rider_id);
CREATE INDEX IF NOT EXISTS idx_bikes_inspection ON public.bikes(inspection_status);

-- Safe column upgrades if tables already existed from an earlier run
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.riders ADD COLUMN IF NOT EXISTS avatar_url TEXT;
ALTER TABLE public.bikes ADD COLUMN IF NOT EXISTS bike_type TEXT NOT NULL DEFAULT 'Standard Commuter';
ALTER TABLE public.bikes ADD COLUMN IF NOT EXISTS image_url TEXT;

-- ============================================================================
-- TABLE 5: fee_types
-- Official Union Fee Schedule & Tariff Rates
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.fee_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT UNIQUE NOT NULL, -- e.g. DAILY_LEVY, SAFETY_FINE, ANNUAL_PERMIT, CUSTOM
    name TEXT UNIQUE NOT NULL,
    description TEXT,
    default_amount NUMERIC(14,2) NOT NULL DEFAULT 0.00 CHECK (default_amount >= 0),
    billing_cycle TEXT NOT NULL CHECK (billing_cycle IN ('DAILY', 'PER_INCIDENT', 'ANNUAL', 'CUSTOM')),
    is_custom_allowed BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fee_types_code ON public.fee_types(code);

-- ============================================================================
-- TABLE 6: daily_logs
-- Immutable Financial Payment Ledger (Append-Only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.daily_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    log_code TEXT UNIQUE NOT NULL, -- e.g. LOG-20261124-001
    bike_id UUID NOT NULL REFERENCES public.bikes(id) ON DELETE RESTRICT,
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE RESTRICT,
    zone_id UUID REFERENCES public.station_zones(id) ON DELETE SET NULL,
    fee_type_id UUID NOT NULL REFERENCES public.fee_types(id) ON DELETE RESTRICT,
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL DEFAULT 'CASH_OFFICIAL' CHECK (payment_method IN ('CASH_OFFICIAL', 'ORANGE_MONEY', 'AFRICEL_MONEY', 'CARD', 'ONLINE')),
    recorded_by_profile_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    notes TEXT,
    paid_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_daily_logs_bike_id ON public.daily_logs(bike_id);
CREATE INDEX IF NOT EXISTS idx_daily_logs_rider_id ON public.daily_logs(rider_id);
CREATE INDEX IF NOT EXISTS idx_daily_logs_paid_at ON public.daily_logs(paid_at);
CREATE INDEX IF NOT EXISTS idx_daily_logs_code ON public.daily_logs(log_code);

-- TRIGGER TO ENFORCE IMMUTABILITY ON daily_logs (No UPDATE or DELETE allowed)
CREATE OR REPLACE FUNCTION public.prevent_daily_logs_modification()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'Audit Violation: public.daily_logs is strictly append-only and immutable. UPDATE or DELETE operations are prohibited.';
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_immutable_daily_logs ON public.daily_logs;
CREATE TRIGGER trg_immutable_daily_logs
BEFORE UPDATE OR DELETE ON public.daily_logs
FOR EACH ROW EXECUTE FUNCTION public.prevent_daily_logs_modification();

-- ============================================================================
-- TABLE 7: payment_receipts
-- Verifiable Digital Payment Receipts
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.payment_receipts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    receipt_number TEXT UNIQUE NOT NULL, -- e.g. RCP-20261124-001
    daily_log_id UUID UNIQUE NOT NULL REFERENCES public.daily_logs(id) ON DELETE RESTRICT,
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE RESTRICT,
    bike_id UUID NOT NULL REFERENCES public.bikes(id) ON DELETE RESTRICT,
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    currency TEXT NOT NULL DEFAULT 'SLE', -- Sierra Leonean Leone
    issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_payment_receipts_number ON public.payment_receipts(receipt_number);
CREATE INDEX IF NOT EXISTS idx_payment_receipts_rider_id ON public.payment_receipts(rider_id);

-- ============================================================================
-- TABLE 8: safety_inspections
-- Regular Roadworthiness & Rider Safety Compliance Inspections
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.safety_inspections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    inspection_code TEXT UNIQUE NOT NULL,
    bike_id UUID NOT NULL REFERENCES public.bikes(id) ON DELETE CASCADE,
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE CASCADE,
    inspector_profile_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    brakes_ok BOOLEAN NOT NULL DEFAULT TRUE,
    lights_ok BOOLEAN NOT NULL DEFAULT TRUE,
    tires_ok BOOLEAN NOT NULL DEFAULT TRUE,
    helmet_gear_ok BOOLEAN NOT NULL DEFAULT TRUE,
    status TEXT NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PASSED', 'PENDING', 'FLAGGED')),
    remarks TEXT,
    inspected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '90 days')
);

CREATE INDEX IF NOT EXISTS idx_inspections_bike_id ON public.safety_inspections(bike_id);
CREATE INDEX IF NOT EXISTS idx_inspections_status ON public.safety_inspections(status);

-- ============================================================================
-- TABLE 9: station_permits
-- Periodic Station Operating Permits & Zone Clearances
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.station_permits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    permit_code TEXT UNIQUE NOT NULL,
    bike_id UUID NOT NULL REFERENCES public.bikes(id) ON DELETE CASCADE,
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE CASCADE,
    zone_id UUID NOT NULL REFERENCES public.station_zones(id) ON DELETE RESTRICT,
    permit_type TEXT NOT NULL DEFAULT 'ANNUAL_OPERATIONAL',
    issued_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expiry_date DATE NOT NULL DEFAULT (CURRENT_DATE + INTERVAL '1 year'),
    fee_amount NUMERIC(14,2) NOT NULL DEFAULT 100000.00 CHECK (fee_amount >= 0),
    status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'EXPIRED', 'REVOKED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_permits_bike ON public.station_permits(bike_id);
CREATE INDEX IF NOT EXISTS idx_permits_code ON public.station_permits(permit_code);

-- ============================================================================
-- TABLE 10: levy_schedules
-- Daily Levy Schedules & Collection Tracking
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.levy_schedules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bike_id UUID NOT NULL REFERENCES public.bikes(id) ON DELETE CASCADE,
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE CASCADE,
    schedule_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expected_amount NUMERIC(14,2) NOT NULL DEFAULT 25000.00,
    paid_amount NUMERIC(14,2) NOT NULL DEFAULT 0.00,
    status TEXT NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PAID', 'PENDING', 'PARTIAL', 'OVERDUE')),
    daily_log_id UUID REFERENCES public.daily_logs(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_levy_schedules_date ON public.levy_schedules(schedule_date);
CREATE INDEX IF NOT EXISTS idx_levy_schedules_bike ON public.levy_schedules(bike_id);

-- ============================================================================
-- TABLE 11: compliance_disputes
-- Rider Payment & Safety Fine Disputes / Appeals
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.compliance_disputes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_code TEXT UNIQUE NOT NULL,
    rider_id UUID NOT NULL REFERENCES public.riders(id) ON DELETE CASCADE,
    bike_id UUID NOT NULL REFERENCES public.bikes(id) ON DELETE CASCADE,
    daily_log_id UUID REFERENCES public.daily_logs(id) ON DELETE SET NULL,
    subject TEXT NOT NULL,
    description TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'IN_REVIEW', 'RESOLVED', 'REJECTED')),
    resolution_notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_disputes_ticket ON public.compliance_disputes(ticket_code);
CREATE INDEX IF NOT EXISTS idx_disputes_rider ON public.compliance_disputes(rider_id);

-- ============================================================================
-- TABLE 12: union_announcements
-- Broadcast Announcements for Okada Union Members and Stations
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.union_announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    zone_id UUID REFERENCES public.station_zones(id) ON DELETE SET NULL,
    priority TEXT NOT NULL DEFAULT 'NORMAL' CHECK (priority IN ('LOW', 'NORMAL', 'HIGH', 'URGENT')),
    published_by_profile_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    published_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- TABLE 13: notifications
-- User-Targeted Alerts (Levy dues, Inspection reminders, Dispute resolutions)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    category TEXT NOT NULL DEFAULT 'PAYMENT' CHECK (category IN ('PAYMENT', 'INSPECTION', 'PERMIT', 'SAFETY', 'GENERAL')),
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_recipient ON public.notifications(recipient_profile_id);

-- ============================================================================
-- TABLE 14: audit_trail_logs
-- Immutable Security & Governance Audit Log
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.audit_trail_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_profile_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    action TEXT NOT NULL,
    table_name TEXT NOT NULL,
    record_id TEXT NOT NULL,
    details JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_created ON public.audit_trail_logs(created_at);

-- ============================================================================
-- TRANSACTIONAL RPC FUNCTION: process_union_payment
-- Performs atomic validation, ledger append, bike dues increment, receipt generation,
-- and audit trail entry inside a single database transaction.
-- ============================================================================
CREATE OR REPLACE FUNCTION public.process_union_payment(
    p_bike_id UUID,
    p_rider_id UUID,
    p_fee_type_id UUID,
    p_amount NUMERIC,
    p_payment_method TEXT DEFAULT 'CASH_OFFICIAL',
    p_notes TEXT DEFAULT NULL,
    p_recorder_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_log_id UUID;
    v_receipt_id UUID;
    v_zone_id UUID;
    v_log_code TEXT;
    v_receipt_number TEXT;
    v_now TIMESTAMPTZ := NOW();
    v_total_dues NUMERIC(14,2);
    v_random_suffix TEXT;
    v_rider_profile_id UUID;
BEGIN
    -- 1. Validation
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Invalid payment amount. Amount must be strictly greater than zero.';
    END IF;

    -- 2. Verify Bike and obtain zone
    SELECT zone_id, total_dues_paid INTO v_zone_id, v_total_dues
    FROM public.bikes
    WHERE id = p_bike_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Motorcycle with ID % not found.', p_bike_id;
    END IF;

    -- 3. Verify Rider
    SELECT profile_id INTO v_rider_profile_id
    FROM public.riders
    WHERE id = p_rider_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Rider with ID % not found.', p_rider_id;
    END IF;

    -- 4. Generate unique business codes
    v_random_suffix := LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0');
    v_log_code := 'LOG-' || TO_CHAR(v_now, 'YYYYMMDD') || '-' || v_random_suffix;
    v_receipt_number := 'RCP-' || TO_CHAR(v_now, 'YYYYMMDD') || '-' || v_random_suffix;

    -- 5. Insert Immutable Daily Log
    INSERT INTO public.daily_logs (
        log_code,
        bike_id,
        rider_id,
        zone_id,
        fee_type_id,
        amount,
        payment_method,
        recorded_by_profile_id,
        notes,
        paid_at
    ) VALUES (
        v_log_code,
        p_bike_id,
        p_rider_id,
        v_zone_id,
        p_fee_type_id,
        p_amount,
        p_payment_method,
        p_recorder_id,
        p_notes,
        v_now
    ) RETURNING id INTO v_log_id;

    -- 6. Insert Official Payment Receipt
    INSERT INTO public.payment_receipts (
        receipt_number,
        daily_log_id,
        rider_id,
        bike_id,
        amount,
        currency,
        issued_at
    ) VALUES (
        v_receipt_number,
        v_log_id,
        p_rider_id,
        p_bike_id,
        p_amount,
        'SLE',
        v_now
    ) RETURNING id INTO v_receipt_id;

    -- 7. Atomically increment bike cumulative total dues paid
    UPDATE public.bikes
    SET total_dues_paid = total_dues_paid + p_amount,
        updated_at = v_now
    WHERE id = p_bike_id
    RETURNING total_dues_paid INTO v_total_dues;

    -- 8. Record in audit trail
    INSERT INTO public.audit_trail_logs (
        actor_profile_id,
        action,
        table_name,
        record_id,
        details
    ) VALUES (
        p_recorder_id,
        'PROCESS_PAYMENT',
        'daily_logs',
        v_log_id::TEXT,
        jsonb_build_object(
            'amount', p_amount,
            'log_code', v_log_code,
            'receipt_number', v_receipt_number,
            'payment_method', p_payment_method,
            'bike_id', p_bike_id,
            'rider_id', p_rider_id
        )
    );

    -- 9. Create notification for rider if linked to a profile
    IF v_rider_profile_id IS NOT NULL THEN
        INSERT INTO public.notifications (
            recipient_profile_id,
            title,
            body,
            category,
            created_at
        ) VALUES (
            v_rider_profile_id,
            'Payment Confirmed',
            'Your payment of Le ' || TO_CHAR(p_amount, 'FM999,999,990.00') || ' has been recorded under receipt ' || v_receipt_number || '.',
            'PAYMENT',
            v_now
        );
    END IF;

    -- 10. Return structured result
    RETURN jsonb_build_object(
        'success', true,
        'log_id', v_log_id,
        'log_code', v_log_code,
        'receipt_id', v_receipt_id,
        'receipt_number', v_receipt_number,
        'amount', p_amount,
        'total_dues_paid', v_total_dues,
        'paid_at', v_now
    );
END;
$$;

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.station_zones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bike_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.riders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bikes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fee_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.safety_inspections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.station_permits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.levy_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.compliance_disputes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.union_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_trail_logs ENABLE ROW LEVEL SECURITY;

-- Read policies (Allow public read for active union operations, lookup, and transparency)
DROP POLICY IF EXISTS "Public read station zones" ON public.station_zones;
CREATE POLICY "Public read station zones" ON public.station_zones FOR SELECT USING (true);
DROP POLICY IF EXISTS "Public read bike types" ON public.bike_types;
CREATE POLICY "Public read bike types" ON public.bike_types FOR SELECT USING (true);
DROP POLICY IF EXISTS "Public read fee types" ON public.fee_types;
CREATE POLICY "Public read fee types" ON public.fee_types FOR SELECT USING (true);
DROP POLICY IF EXISTS "Public read announcements" ON public.union_announcements;
CREATE POLICY "Public read announcements" ON public.union_announcements FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read profiles" ON public.profiles;
CREATE POLICY "Read profiles" ON public.profiles FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read riders" ON public.riders;
CREATE POLICY "Read riders" ON public.riders FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read bikes" ON public.bikes;
CREATE POLICY "Read bikes" ON public.bikes FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read daily logs" ON public.daily_logs;
CREATE POLICY "Read daily logs" ON public.daily_logs FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read receipts" ON public.payment_receipts;
CREATE POLICY "Read receipts" ON public.payment_receipts FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read inspections" ON public.safety_inspections;
CREATE POLICY "Read inspections" ON public.safety_inspections FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read permits" ON public.station_permits;
CREATE POLICY "Read permits" ON public.station_permits FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read levy schedules" ON public.levy_schedules;
CREATE POLICY "Read levy schedules" ON public.levy_schedules FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read disputes" ON public.compliance_disputes;
CREATE POLICY "Read disputes" ON public.compliance_disputes FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read notifications" ON public.notifications;
CREATE POLICY "Read notifications" ON public.notifications FOR SELECT USING (true);
DROP POLICY IF EXISTS "Read audit logs" ON public.audit_trail_logs;
CREATE POLICY "Read audit logs" ON public.audit_trail_logs FOR SELECT USING (true);

-- Write policies (Profiles, Riders, Bikes, Ledger, Inspections, Disputes, Notifications, Audit)
DROP POLICY IF EXISTS "Insert profiles" ON public.profiles;
CREATE POLICY "Insert profiles" ON public.profiles FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Update profiles" ON public.profiles;
CREATE POLICY "Update profiles" ON public.profiles FOR UPDATE USING (true);
DROP POLICY IF EXISTS "Insert daily logs" ON public.daily_logs;
CREATE POLICY "Insert daily logs" ON public.daily_logs FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Insert payment receipts" ON public.payment_receipts;
CREATE POLICY "Insert payment receipts" ON public.payment_receipts FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Update bikes" ON public.bikes;
CREATE POLICY "Update bikes" ON public.bikes FOR UPDATE USING (true);
DROP POLICY IF EXISTS "Insert riders" ON public.riders;
CREATE POLICY "Insert riders" ON public.riders FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Update riders" ON public.riders;
CREATE POLICY "Update riders" ON public.riders FOR UPDATE USING (true);
DROP POLICY IF EXISTS "Insert bikes" ON public.bikes;
CREATE POLICY "Insert bikes" ON public.bikes FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Insert inspections" ON public.safety_inspections;
CREATE POLICY "Insert inspections" ON public.safety_inspections FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Update inspections" ON public.safety_inspections;
CREATE POLICY "Update inspections" ON public.safety_inspections FOR UPDATE USING (true);
DROP POLICY IF EXISTS "Insert disputes" ON public.compliance_disputes;
CREATE POLICY "Insert disputes" ON public.compliance_disputes FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Update disputes" ON public.compliance_disputes;
CREATE POLICY "Update disputes" ON public.compliance_disputes FOR UPDATE USING (true);
DROP POLICY IF EXISTS "Insert notifications" ON public.notifications;
CREATE POLICY "Insert notifications" ON public.notifications FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Update notifications" ON public.notifications;
CREATE POLICY "Update notifications" ON public.notifications FOR UPDATE USING (true);
DROP POLICY IF EXISTS "Insert audit logs" ON public.audit_trail_logs;
CREATE POLICY "Insert audit logs" ON public.audit_trail_logs FOR INSERT WITH CHECK (true);

-- ============================================================================
-- TRANSITFLOW SL: Seed Data for Supabase PostgreSQL
-- Realistic Freetown Okada Union Initial State with Real Unsplash Photography
-- ============================================================================

-- 1. SEED STATION ZONES
INSERT INTO public.station_zones (id, zone_code, name, district, city, coordinator_name, phone_contact, is_active)
VALUES
    ('11111111-1111-1111-1111-111111111001', 'LMJ-01', 'Lumley Junction', 'Western Area Urban', 'Freetown', 'Pa Sahr Fofanah', '+232 76 112233', true),
    ('11111111-1111-1111-1111-111111111002', 'WEL-02', 'Wellington Station', 'Western Area Urban', 'Freetown', 'Chief Abu Kargbo', '+232 77 223344', true),
    ('11111111-1111-1111-1111-111111111003', 'KSY-03', 'Kissy Road Station', 'Western Area Urban', 'Freetown', 'Amadu Bundu', '+232 78 334455', true),
    ('11111111-1111-1111-1111-111111111004', 'ABD-04', 'Aberdeen Station', 'Western Area Urban', 'Freetown', 'Momoh Tarawally', '+232 79 445566', true),
    ('11111111-1111-1111-1111-111111111005', 'CCX-05', 'Congo Cross', 'Western Area Urban', 'Freetown', 'Ibrahim Turay', '+232 88 556677', true),
    ('11111111-1111-1111-1111-111111111006', 'CTR-06', 'Central Station', 'Western Area Urban', 'Freetown', 'Morlai Koroma', '+232 30 667788', true)
ON CONFLICT (zone_code) DO NOTHING;

-- 2. SEED MOTORCYCLE TYPES CATALOG
INSERT INTO public.bike_types (slug, type_name, make, model, engine_spec, seat_capacity, typical_color, description, image_url)
VALUES
    ('standard-commuter', 'Standard Commuter', 'Bajaj', 'Bajaj Boxer 150', '144.8cc • 4-Speed', 'Rider + 1 Passenger', 'Red', 'Heavy-duty commuter frame built for Freetown hills, rough feeder roads, and daily passenger runs.', 'https://images.unsplash.com/photo-1710071334256-5c0bc0575b35?auto=format&fit=crop&w=1000&q=80'),
    ('heavy-duty-taxi', 'Heavy-Duty Taxi', 'TVS', 'TVS Star HLX', '124.5cc • Dual Shock', 'Rider + 1 Passenger', 'Blue', 'Reinforced suspension and extended padded saddle suited for high-frequency central terminal routes.', 'https://images.unsplash.com/photo-1594333039869-a430070803d8?auto=format&fit=crop&w=1000&q=80'),
    ('urban-street', 'Urban Street', 'TVS', 'TVS Star', '109.7cc • Fuel Saver', 'Rider + 1 Passenger', 'Black', 'Lightweight nimble commuter designed for congested downtown corridors and low fuel consumption.', 'https://images.unsplash.com/photo-1723507297977-423316adff87?auto=format&fit=crop&w=1000&q=80'),
    ('utility-cargo', 'Utility & Cargo', 'Haojue', 'Haojue 125', '124cc • Rear Rack', 'Rider + Cargo / 1 Pax', 'Silver', 'Balanced chassis with durable rear carrier mount for market goods and cross-station transit.', 'https://images.unsplash.com/photo-1588627541420-fce3f661b779?auto=format&fit=crop&w=1000&q=80'),
    ('light-step-through', 'Light Step-Through', 'TVS', 'TVS XL 100', '99.7cc • Automatic', 'Rider + Parcel Deck', 'White', 'Easy step-through utility moped ideal for short urban hops and express parcel delivery.', 'https://images.unsplash.com/photo-1617347454431-f49d7ff5c3b1?auto=format&fit=crop&w=1000&q=80'),
    ('long-range-touring', 'Long-Range Touring', 'Honda', 'Honda Ace 125', '125cc • Long Wheelbase', 'Rider + 1 Passenger', 'Red', 'Smooth highway stability for Lumley-to-Wellington and outer Western Area corridors.', 'https://images.unsplash.com/photo-1653064098555-ae5a6e81ec05?auto=format&fit=crop&w=1000&q=80')
ON CONFLICT (slug) DO NOTHING;

-- 3. SEED FEE TYPES (Tariff Rates in Sierra Leonean Leones)
INSERT INTO public.fee_types (id, code, name, description, default_amount, billing_cycle, is_custom_allowed, is_active)
VALUES
    ('22222222-2222-2222-2222-222222222001', 'DAILY_LEVY', 'Daily Levy', 'Standard daily operational union road dues', 25000.00, 'DAILY', false, true),
    ('22222222-2222-2222-2222-222222222002', 'SAFETY_FINE', 'Safety Fine', 'Fine for helmet, lighting, or traffic non-compliance', 15000.00, 'PER_INCIDENT', false, true),
    ('22222222-2222-2222-2222-222222222003', 'ANNUAL_PERMIT', 'Annual Permit', 'Yearly union terminal registration & operational badge', 100000.00, 'ANNUAL', false, true),
    ('22222222-2222-2222-2222-222222222004', 'CUSTOM_PAYMENT', 'Custom Payment', 'Special levies, welfare contributions, or penalty arrears', 0.00, 'CUSTOM', true, true)
ON CONFLICT (code) DO NOTHING;

-- 4. SEED PROFILES (Real Unsplash Human Portraits)
INSERT INTO public.profiles (id, username, full_name, phone_number, role, avatar_url, auth_provider)
VALUES
    ('33333333-3333-3333-3333-333333333001', 'admin_usman', 'Alhaji Osman Bah', '+232 76 123456', 'admin', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&crop=faces&q=80', 'email'),
    ('33333333-3333-3333-3333-333333333002', 'inspector_alpha', 'Officer Alpha Sesay', '+232 77 998877', 'inspector', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400&h=400&fit=crop&crop=faces&q=80', 'email'),
    ('33333333-3333-3333-3333-333333333003', 'exec_mohamed', 'Chief Mohamed Mansaray', '+232 78 443322', 'executive', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&h=400&fit=crop&crop=faces&q=80', 'email'),
    ('33333333-3333-3333-3333-333333333004', 'R001', 'Alhaji Bah', '+232 76 123456', 'rider', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400&h=400&fit=crop&crop=faces&q=80', 'email'),
    ('33333333-3333-3333-3333-333333333005', 'R002', 'Siddiq Kamara', '+232 88 987654', 'rider', 'https://images.unsplash.com/photo-1531384441138-2736e62e0919?w=400&h=400&fit=crop&crop=faces&q=80', 'email'),
    ('33333333-3333-3333-3333-333333333006', 'R003', 'Ibrahim Bah', '+232 88 057322', 'rider', 'https://images.unsplash.com/photo-1522529599102-193c0d76b5b6?w=400&h=400&fit=crop&crop=faces&q=80', 'email')
ON CONFLICT (id) DO NOTHING;

-- 5. SEED RIDERS
INSERT INTO public.riders (id, rider_code, profile_id, full_name, phone_number, license_number, zone_id, avatar_url, emergency_contact_name, emergency_contact_phone, status, registered_at)
VALUES
    ('44444444-4444-4444-4444-444444444001', 'R001', '33333333-3333-3333-3333-333333333004', 'Alhaji Bah', '076123456', 'SL-LIC-9981', '11111111-1111-1111-1111-111111111001', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400&h=400&fit=crop&crop=faces&q=80', 'Fatmata Bah', '076998811', 'ACTIVE', NOW() - INTERVAL '60 days'),
    ('44444444-4444-4444-4444-444444444002', 'R002', '33333333-3333-3333-3333-333333333005', 'Siddiq Kamara', '088987654', 'SL-LIC-4432', '11111111-1111-1111-1111-111111111006', 'https://images.unsplash.com/photo-1531384441138-2736e62e0919?w=400&h=400&fit=crop&crop=faces&q=80', 'Kadiatu Kamara', '088223344', 'ACTIVE', NOW() - INTERVAL '45 days'),
    ('44444444-4444-4444-4444-444444444003', 'R003', '33333333-3333-3333-3333-333333333006', 'Ibrahim Bah', '088057322', 'SL-LIC-8812', '11111111-1111-1111-1111-111111111001', 'https://images.unsplash.com/photo-1522529599102-193c0d76b5b6?w=400&h=400&fit=crop&crop=faces&q=80', 'Mariama Bah', '077556677', 'ACTIVE', NOW() - INTERVAL '10 days'),
    ('44444444-4444-4444-4444-444444444004', 'R004', NULL, 'Santigie Koroma', '077334455', 'SL-LIC-7721', '11111111-1111-1111-1111-111111111003', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&crop=faces&q=80', 'Zainab Koroma', '077889900', 'ACTIVE', NOW() - INTERVAL '30 days'),
    ('44444444-4444-4444-4444-444444444005', 'R005', NULL, 'Brima Bangura', '078990011', 'SL-LIC-5510', '11111111-1111-1111-1111-111111111002', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&h=400&fit=crop&crop=faces&q=80', 'Hawa Bangura', '078112233', 'ACTIVE', NOW() - INTERVAL '20 days'),
    ('44444444-4444-4444-4444-444444444006', 'R006', NULL, 'Dauda Conteh', '076554433', 'SL-LIC-6623', '11111111-1111-1111-1111-111111111005', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400&h=400&fit=crop&crop=faces&q=80', 'Aminata Conteh', '076223344', 'ACTIVE', NOW() - INTERVAL '50 days')
ON CONFLICT (rider_code) DO NOTHING;

-- 6. SEED MOTORCYCLES (BIKES WITH TYPES & REAL UNSPLASH PHOTOS)
INSERT INTO public.bikes (id, plate_number, rider_id, zone_id, make, model, bike_type, color, manufacture_year, chassis_number, image_url, inspection_status, is_inspected, total_dues_paid)
VALUES
    ('55555555-5555-5555-5555-555555555001', 'BKE-101', '44444444-4444-4444-4444-444444444001', '11111111-1111-1111-1111-111111111001', 'Bajaj', 'Bajaj Boxer 150', 'Standard Commuter', 'Red', 2023, 'MD2A18AX8NC10101', 'https://images.unsplash.com/photo-1710071334256-5c0bc0575b35?auto=format&fit=crop&w=1000&q=80', 'PASSED', true, 75000.00),
    ('55555555-5555-5555-5555-555555555002', 'BKE-202', '44444444-4444-4444-4444-444444444002', '11111111-1111-1111-1111-111111111006', 'TVS', 'TVS Star HLX', 'Heavy-Duty Taxi', 'Blue', 2022, 'MD6A22BY9MC20202', 'https://images.unsplash.com/photo-1594333039869-a430070803d8?auto=format&fit=crop&w=1000&q=80', 'FLAGGED', false, 45000.00),
    ('55555555-5555-5555-5555-555555555003', 'BKE-103', '44444444-4444-4444-4444-444444444003', '11111111-1111-1111-1111-111111111001', 'TVS', 'TVS Star', 'Urban Street', 'Black', 2024, 'MD6A25CZ2PC30303', 'https://images.unsplash.com/photo-1723507297977-423316adff87?auto=format&fit=crop&w=1000&q=80', 'PASSED', true, 0.00),
    ('55555555-5555-5555-5555-555555555004', 'BKE-304', '44444444-4444-4444-4444-444444444004', '11111111-1111-1111-1111-111111111003', 'Haojue', 'Haojue 125', 'Utility & Cargo', 'Silver', 2023, 'LC3A19DX4NC40404', 'https://images.unsplash.com/photo-1588627541420-fce3f661b779?auto=format&fit=crop&w=1000&q=80', 'PASSED', true, 50000.00),
    ('55555555-5555-5555-5555-555555555005', 'BKE-405', '44444444-4444-4444-4444-444444444005', '11111111-1111-1111-1111-111111111002', 'Bajaj', 'Bajaj Boxer 150', 'Standard Commuter', 'Yellow', 2021, 'MD2A15EX5MC50505', 'https://images.unsplash.com/photo-1710071334256-5c0bc0575b35?auto=format&fit=crop&w=1000&q=80', 'PENDING', false, 25000.00),
    ('55555555-5555-5555-5555-555555555006', 'BKE-506', '44444444-4444-4444-4444-444444444006', '11111111-1111-1111-1111-111111111005', 'TVS', 'TVS XL 100', 'Light Step-Through', 'White', 2023, 'MD6A18FZ7NC60606', 'https://images.unsplash.com/photo-1617347454431-f49d7ff5c3b1?auto=format&fit=crop&w=1000&q=80', 'PASSED', true, 100000.00)
ON CONFLICT (plate_number) DO NOTHING;

-- 6. SEED IMMUTABLE DAILY LOGS
INSERT INTO public.daily_logs (id, log_code, bike_id, rider_id, zone_id, fee_type_id, amount, payment_method, recorded_by_profile_id, notes, paid_at)
VALUES
    ('66666666-6666-6666-6666-666666666001', 'LOG-20261120-001', '55555555-5555-5555-5555-555555555001', '44444444-4444-4444-4444-444444444001', '11111111-1111-1111-1111-111111111001', '22222222-2222-2222-2222-222222222001', 25000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333001', 'Regular morning levy payment at Lumley Junction', NOW() - INTERVAL '4 days'),
    ('66666666-6666-6666-6666-666666666002', 'LOG-20261121-002', '55555555-5555-5555-5555-555555555001', '44444444-4444-4444-4444-444444444001', '11111111-1111-1111-1111-111111111001', '22222222-2222-2222-2222-222222222001', 25000.00, 'ORANGE_MONEY', '33333333-3333-3333-3333-333333333001', 'Mobile money levy transaction', NOW() - INTERVAL '3 days'),
    ('66666666-6666-6666-6666-666666666003', 'LOG-20261122-003', '55555555-5555-5555-5555-555555555001', '44444444-4444-4444-4444-444444444001', '11111111-1111-1111-1111-111111111001', '22222222-2222-2222-2222-222222222001', 25000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333001', 'Lumley Terminal gate clearance', NOW() - INTERVAL '2 days'),
    ('66666666-6666-6666-6666-666666666004', 'LOG-20261122-004', '55555555-5555-5555-5555-555555555002', '44444444-4444-4444-4444-444444444002', '11111111-1111-1111-1111-111111111006', '22222222-2222-2222-2222-222222222002', 15000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333002', 'Safety fine: Missing side mirror at Central Station', NOW() - INTERVAL '2 days'),
    ('66666666-6666-6666-6666-666666666005', 'LOG-20261123-005', '55555555-5555-5555-5555-555555555002', '44444444-4444-4444-4444-444444444002', '11111111-1111-1111-1111-111111111006', '22222222-2222-2222-2222-222222222002', 15000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333002', 'Safety fine: Passenger unfastened helmet', NOW() - INTERVAL '1 day'),
    ('66666666-6666-6666-6666-666666666006', 'LOG-20261123-006', '55555555-5555-5555-5555-555555555002', '44444444-4444-4444-4444-444444444002', '11111111-1111-1111-1111-111111111006', '22222222-2222-2222-2222-222222222002', 15000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333002', 'Safety fine: Tail light failure', NOW() - INTERVAL '18 hours'),
    ('66666666-6666-6666-6666-666666666007', 'LOG-20261123-007', '55555555-5555-5555-5555-555555555004', '44444444-4444-4444-4444-444444444004', '11111111-1111-1111-1111-111111111003', '22222222-2222-2222-2222-222222222001', 25000.00, 'AFRICEL_MONEY', '33333333-3333-3333-3333-333333333001', 'Kissy Road Station terminal dues', NOW() - INTERVAL '12 hours'),
    ('66666666-6666-6666-6666-666666666008', 'LOG-20261124-008', '55555555-5555-5555-5555-555555555004', '44444444-4444-4444-4444-444444444004', '11111111-1111-1111-1111-111111111003', '22222222-2222-2222-2222-222222222001', 25000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333001', 'Daily levy collection Kissy', NOW() - INTERVAL '2 hours'),
    ('66666666-6666-6666-6666-666666666009', 'LOG-20261123-009', '55555555-5555-5555-5555-555555555005', '44444444-4444-4444-4444-444444444005', '11111111-1111-1111-1111-111111111002', '22222222-2222-2222-2222-222222222001', 25000.00, 'CASH_OFFICIAL', '33333333-3333-3333-3333-333333333001', 'Wellington Station regular dues', NOW() - INTERVAL '15 hours'),
    ('66666666-6666-6666-6666-666666666010', 'LOG-20261120-010', '55555555-5555-5555-5555-555555555006', '44444444-4444-4444-4444-444444444006', '11111111-1111-1111-1111-111111111005', '22222222-2222-2222-2222-222222222003', 100000.00, 'ONLINE', '33333333-3333-3333-3333-333333333001', 'Annual Station Operating Permit 2026-2027', NOW() - INTERVAL '5 days')
ON CONFLICT (log_code) DO NOTHING;

-- 7. SEED OFFICIAL PAYMENT RECEIPTS
INSERT INTO public.payment_receipts (id, receipt_number, daily_log_id, rider_id, bike_id, amount, currency, issued_at)
VALUES
    ('77777777-7777-7777-7777-777777777001', 'RCP-20261120-001', '66666666-6666-6666-6666-666666666001', '44444444-4444-4444-4444-444444444001', '55555555-5555-5555-5555-555555555001', 25000.00, 'SLE', NOW() - INTERVAL '4 days'),
    ('77777777-7777-7777-7777-777777777002', 'RCP-20261121-002', '66666666-6666-6666-6666-666666666002', '44444444-4444-4444-4444-444444444001', '55555555-5555-5555-5555-555555555001', 25000.00, 'SLE', NOW() - INTERVAL '3 days'),
    ('77777777-7777-7777-7777-777777777003', 'RCP-20261122-003', '66666666-6666-6666-6666-666666666003', '44444444-4444-4444-4444-444444444001', '55555555-5555-5555-5555-555555555001', 25000.00, 'SLE', NOW() - INTERVAL '2 days'),
    ('77777777-7777-7777-7777-777777777004', 'RCP-20261122-004', '66666666-6666-6666-6666-666666666004', '44444444-4444-4444-4444-444444444002', '55555555-5555-5555-5555-555555555002', 15000.00, 'SLE', NOW() - INTERVAL '2 days'),
    ('77777777-7777-7777-7777-777777777005', 'RCP-20261123-005', '66666666-6666-6666-6666-666666666005', '44444444-4444-4444-4444-444444444002', '55555555-5555-5555-5555-555555555002', 15000.00, 'SLE', NOW() - INTERVAL '1 day'),
    ('77777777-7777-7777-7777-777777777006', 'RCP-20261123-006', '66666666-6666-6666-6666-666666666006', '44444444-4444-4444-4444-444444444002', '55555555-5555-5555-5555-555555555002', 15000.00, 'SLE', NOW() - INTERVAL '18 hours'),
    ('77777777-7777-7777-7777-777777777007', 'RCP-20261123-007', '66666666-6666-6666-6666-666666666007', '44444444-4444-4444-4444-444444444004', '55555555-5555-5555-5555-555555555004', 25000.00, 'SLE', NOW() - INTERVAL '12 hours'),
    ('77777777-7777-7777-7777-777777777008', 'RCP-20261124-008', '66666666-6666-6666-6666-666666666008', '44444444-4444-4444-4444-444444444004', '55555555-5555-5555-5555-555555555004', 25000.00, 'SLE', NOW() - INTERVAL '2 hours'),
    ('77777777-7777-7777-7777-777777777009', 'RCP-20261123-009', '66666666-6666-6666-6666-666666666009', '44444444-4444-4444-4444-444444444005', '55555555-5555-5555-5555-555555555005', 25000.00, 'SLE', NOW() - INTERVAL '15 hours'),
    ('77777777-7777-7777-7777-777777777010', 'RCP-20261120-010', '66666666-6666-6666-6666-666666666010', '44444444-4444-4444-4444-444444444006', '55555555-5555-5555-5555-555555555006', 100000.00, 'SLE', NOW() - INTERVAL '5 days')
ON CONFLICT (receipt_number) DO NOTHING;

-- 8. SEED SAFETY INSPECTIONS
INSERT INTO public.safety_inspections (id, inspection_code, bike_id, rider_id, inspector_profile_id, brakes_ok, lights_ok, tires_ok, helmet_gear_ok, status, remarks, inspected_at, expires_at)
VALUES
    ('88888888-8888-8888-8888-888888888001', 'INSP-202611-001', '55555555-5555-5555-5555-555555555001', '44444444-4444-4444-4444-444444444001', '33333333-3333-3333-3333-333333333002', true, true, true, true, 'PASSED', 'Full mechanical inspection passed. Dual safety helmets verified.', NOW() - INTERVAL '10 days', NOW() + INTERVAL '80 days'),
    ('88888888-8888-8888-8888-888888888002', 'INSP-202611-002', '55555555-5555-5555-5555-555555555002', '44444444-4444-4444-4444-444444444002', '33333333-3333-3333-3333-333333333002', true, false, false, true, 'FLAGGED', 'Worn rear tyre tread and defective tail indicator. Immediate repair required.', NOW() - INTERVAL '2 days', NOW() + INTERVAL '7 days'),
    ('88888888-8888-8888-8888-888888888003', 'INSP-202611-003', '55555555-5555-5555-5555-555555555003', '44444444-4444-4444-4444-444444444003', '33333333-3333-3333-3333-333333333002', true, true, true, true, 'PASSED', 'Brand new motorcycle inspection passed at Lumley.', NOW() - INTERVAL '5 days', NOW() + INTERVAL '85 days'),
    ('88888888-8888-8888-8888-888888888004', 'INSP-202611-004', '55555555-5555-5555-5555-555555555004', '44444444-4444-4444-4444-444444444004', '33333333-3333-3333-3333-333333333002', true, true, true, true, 'PASSED', 'Passed periodic inspection at Kissy Road Station.', NOW() - INTERVAL '15 days', NOW() + INTERVAL '75 days'),
    ('88888888-8888-8888-8888-888888888005', 'INSP-202611-005', '55555555-5555-5555-5555-555555555006', '44444444-4444-4444-4444-444444444006', '33333333-3333-3333-3333-333333333002', true, true, true, true, 'PASSED', 'Congo Cross safety check approved.', NOW() - INTERVAL '20 days', NOW() + INTERVAL '70 days')
ON CONFLICT (inspection_code) DO NOTHING;

-- 9. SEED STATION PERMITS
INSERT INTO public.station_permits (id, permit_code, bike_id, rider_id, zone_id, permit_type, issued_date, expiry_date, fee_amount, status)
VALUES
    ('99999999-9999-9999-9999-999999999001', 'PMT-2026-LMJ-001', '55555555-5555-5555-5555-555555555001', '44444444-4444-4444-4444-444444444001', '11111111-1111-1111-1111-111111111001', 'ANNUAL_OPERATIONAL', CURRENT_DATE - 60, CURRENT_DATE + 305, 100000.00, 'ACTIVE'),
    ('99999999-9999-9999-9999-999999999002', 'PMT-2026-CTR-002', '55555555-5555-5555-5555-555555555002', '44444444-4444-4444-4444-444444444002', '11111111-1111-1111-1111-111111111006', 'ANNUAL_OPERATIONAL', CURRENT_DATE - 45, CURRENT_DATE + 320, 100000.00, 'ACTIVE'),
    ('99999999-9999-9999-9999-999999999003', 'PMT-2026-CCX-003', '55555555-5555-5555-5555-555555555006', '44444444-4444-4444-4444-444444444006', '11111111-1111-1111-1111-111111111005', 'ANNUAL_OPERATIONAL', CURRENT_DATE - 5, CURRENT_DATE + 360, 100000.00, 'ACTIVE')
ON CONFLICT (permit_code) DO NOTHING;

-- 10. SEED COMPLIANCE DISPUTES / APPEALS
INSERT INTO public.compliance_disputes (id, ticket_code, rider_id, bike_id, daily_log_id, subject, description, status, resolution_notes, created_at)
VALUES
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaa01', 'DISP-2026-001', '44444444-4444-4444-4444-444444444002', '55555555-5555-5555-5555-555555555002', '66666666-6666-6666-6666-666666666005', 'Safety Fine Appeal: Helmet Clip Was Intact', 'Rider states passenger helmet strap was functional and collector misjudged at Central Station.', 'IN_REVIEW', 'Inspector Alpha Sesay scheduled for re-examination.', NOW() - INTERVAL '1 day'),
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaa02', 'DISP-2026-002', '44444444-4444-4444-4444-444444444001', '55555555-5555-5555-5555-555555555001', NULL, 'Levy Double Deduction Query', 'Inquiring regarding system sync of Orange Money levy payment.', 'RESOLVED', 'Ledger verified and receipt RCP-20261121-002 credited successfully.', NOW() - INTERVAL '3 days')
ON CONFLICT (ticket_code) DO NOTHING;

-- 11. SEED UNION ANNOUNCEMENTS
INSERT INTO public.union_announcements (id, title, message, zone_id, priority, published_by_profile_id, published_at)
VALUES
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', 'SDG 11 Road Safety Campaign Launch', 'All commercial riders across Freetown are reminded that helmet compliance for both rider and passenger is mandatory. Station marshals will enforce zero-tolerance starting Monday.', NULL, 'HIGH', '33333333-3333-3333-3333-333333333003', NOW() - INTERVAL '2 days'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb02', 'Digital Payment Gateway Adoption', 'TransitFlow SL in-app levy collection is now live at Lumley Junction, Central Station, and Kissy Road. Avoid cash leakage and request your instant digital receipt.', '11111111-1111-1111-1111-111111111001', 'NORMAL', '33333333-3333-3333-3333-333333333001', NOW() - INTERVAL '1 day'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb03', 'Annual Permit Renewal Grace Period', 'Executive committee extends 2026-2027 annual station permit renewal grace period through end of next month.', NULL, 'NORMAL', '33333333-3333-3333-3333-333333333003', NOW() - INTERVAL '6 hours')
ON CONFLICT (id) DO NOTHING;

-- 12. SEED NOTIFICATIONS
INSERT INTO public.notifications (id, recipient_profile_id, title, body, category, is_read, created_at)
VALUES
    ('cccccccc-cccc-cccc-cccc-cccccccccc01', '33333333-3333-3333-3333-333333333004', 'Daily Levy Payment Recorded', 'Your payment of Le 25,000.00 has been verified under receipt RCP-20261122-003.', 'PAYMENT', true, NOW() - INTERVAL '2 days'),
    ('cccccccc-cccc-cccc-cccc-cccccccccc02', '33333333-3333-3333-3333-333333333004', 'Safety Inspection Passed', 'Your bike BKE-101 has PASSED roadworthiness inspection. Valid for 90 days.', 'INSPECTION', false, NOW() - INTERVAL '10 days'),
    ('cccccccc-cccc-cccc-cccc-cccccccccc03', '33333333-3333-3333-3333-333333333005', 'Inspection Flagged - Action Required', 'Bike BKE-202 flagged for rear tyre tread and tail indicator. Please visit an inspector.', 'INSPECTION', false, NOW() - INTERVAL '2 days'),
    ('cccccccc-cccc-cccc-cccc-cccccccccc04', '33333333-3333-3333-3333-333333333006', 'Welcome to TransitFlow SL', 'Welcome Ibrahim Bah! Your rider profile R003 is active with TVS Star (BKE-103).', 'GENERAL', true, NOW() - INTERVAL '10 days')
ON CONFLICT (id) DO NOTHING;

-- 13. SEED AUDIT TRAIL LOGS
INSERT INTO public.audit_trail_logs (id, actor_profile_id, action, table_name, record_id, details, created_at)
VALUES
    ('dddddddd-dddd-dddd-dddd-dddddddddd01', '33333333-3333-3333-3333-333333333001', 'SYSTEM_INITIALIZE', 'system', 'transitflow_sl', '{"version": "2.0.0", "target": "Sierra Leone Okada Union"}'::jsonb, NOW() - INTERVAL '60 days'),
    ('dddddddd-dddd-dddd-dddd-dddddddddd02', '33333333-3333-3333-3333-333333333001', 'PROCESS_PAYMENT', 'daily_logs', '66666666-6666-6666-6666-666666666001', '{"amount": 25000, "plate": "BKE-101", "log_code": "LOG-20261120-001"}'::jsonb, NOW() - INTERVAL '4 days'),
    ('dddddddd-dddd-dddd-dddd-dddddddddd03', '33333333-3333-3333-3333-333333333002', 'RECORD_INSPECTION', 'safety_inspections', '88888888-8888-8888-8888-888888888002', '{"status": "FLAGGED", "plate": "BKE-202"}'::jsonb, NOW() - INTERVAL '2 days')
ON CONFLICT (id) DO NOTHING;
