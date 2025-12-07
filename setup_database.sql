-- 🚀 COMPLETE DATABASE SETUP FOR BOOKING SAAS PLATFORM
-- Run this ENTIRE file in Supabase SQL Editor to set up the complete database

-- This will create:
-- 1. Freelancers table (user accounts)
-- 2. Services table (freelancer offerings)
-- 3. Bookings table (with payment tracking)
-- 4. Social integrations table (Instagram, WhatsApp, TikTok)

-- ============================================================================
-- 1. FREELANCERS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS freelancers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Authentication (managed by Supabase Auth)
    auth_user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Profile Information
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    business_name VARCHAR(255),
    phone VARCHAR(50),
    timezone VARCHAR(100) DEFAULT 'UTC',
    
    -- Booking Configuration
    booking_slug VARCHAR(100) UNIQUE NOT NULL, -- URL: /book/jane-designer
    profile_image_url TEXT,
    bio TEXT,
    
    -- Platform Settings
    is_active BOOLEAN DEFAULT true,
    is_verified BOOLEAN DEFAULT false,
    
    -- Payment Configuration (Stripe Connect)
    stripe_account_id VARCHAR(255),
    stripe_onboarding_complete BOOLEAN DEFAULT false,
    payment_enabled BOOLEAN DEFAULT false,
    
    -- Social Media Integration Status
    instagram_connected BOOLEAN DEFAULT false,
    whatsapp_connected BOOLEAN DEFAULT false,
    tiktok_connected BOOLEAN DEFAULT false,
    
    -- Simple Payment Details (NO gateway needed!)
    upi_id VARCHAR(255), -- For Indian freelancers: 9876543210@paytm
    paypal_email VARCHAR(255), -- For international: freelancer@email.com
    
    -- Calendar Integration
    google_calendar_connected BOOLEAN DEFAULT false,
    google_calendar_refresh_token TEXT,
    
    -- Usage & Analytics
    total_bookings INTEGER DEFAULT 0,
    total_revenue DECIMAL(10, 2) DEFAULT 0.00,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_login_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_freelancers_slug ON freelancers(booking_slug);
CREATE INDEX IF NOT EXISTS idx_freelancers_email ON freelancers(email);
CREATE INDEX IF NOT EXISTS idx_freelancers_auth_user ON freelancers(auth_user_id);
CREATE INDEX IF NOT EXISTS idx_freelancers_active ON freelancers(is_active);

ALTER TABLE freelancers ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Freelancers can view own profile" ON freelancers
    FOR SELECT USING (auth.uid() = auth_user_id);

CREATE POLICY "Freelancers can update own profile" ON freelancers
    FOR UPDATE USING (auth.uid() = auth_user_id);

CREATE POLICY "Public can view active freelancers" ON freelancers
    FOR SELECT USING (is_active = true);

-- ============================================================================
-- 2. SERVICES TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    freelancer_id UUID REFERENCES freelancers(id) ON DELETE CASCADE NOT NULL,
    
    -- Service Details
    name VARCHAR(255) NOT NULL,
    description TEXT,
    duration_minutes INTEGER NOT NULL DEFAULT 60,
    
    -- Pricing
    price DECIMAL(10, 2) NOT NULL,
    deposit_percentage INTEGER DEFAULT 10,
    deposit_amount DECIMAL(10, 2) GENERATED ALWAYS AS (price * deposit_percentage / 100.0) STORED,
    
    -- Currency
    currency VARCHAR(3) DEFAULT 'USD',
    
    -- Availability
    is_active BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_services_freelancer ON services(freelancer_id);
CREATE INDEX IF NOT EXISTS idx_services_active ON services(is_active, freelancer_id);

ALTER TABLE services ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Freelancers can manage own services" ON services
    FOR ALL USING (freelancer_id IN (SELECT id FROM freelancers WHERE auth_user_id = auth.uid()));

CREATE POLICY "Public can view active services" ON services
    FOR SELECT USING (is_active = true);

-- ============================================================================
-- 3. BOOKINGS TABLE (ENHANCED)
-- ============================================================================

DROP TABLE IF EXISTS bookings CASCADE;

CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Relationships
    freelancer_id UUID REFERENCES freelancers(id) ON DELETE CASCADE NOT NULL,
    service_id UUID REFERENCES services(id) ON DELETE SET NULL,
    
    -- Booking Details
    booking_date DATE NOT NULL,
    time_slot VARCHAR(10) NOT NULL,
    
    -- Client Information
    client_name VARCHAR(255) NOT NULL,
    client_email VARCHAR(255) NOT NULL,
    client_phone VARCHAR(50),
    
    -- Pricing & Payment
    total_amount DECIMAL(10, 2) NOT NULL,
    deposit_amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    
    -- Payment Status
    payment_status VARCHAR(50) DEFAULT 'pending',
    payment_intent_id VARCHAR(255),
    payment_date TIMESTAMPTZ,
    
    -- Platform Fee (0% now, 1% later when we scale)
    platform_fee_percentage DECIMAL(5, 2) DEFAULT 0.00,
    platform_fee_amount DECIMAL(10, 2) DEFAULT 0.00,
    
    -- Booking Status
    status VARCHAR(50) DEFAULT 'pending',
    
    -- Calendar Integration
    google_calendar_event_id VARCHAR(255),
    calendar_synced BOOLEAN DEFAULT false,
    
    -- Source Tracking
    booking_source VARCHAR(50),
    
    -- Notes
    client_notes TEXT,
    freelancer_notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_bookings_freelancer ON bookings(freelancer_id);
CREATE INDEX IF NOT EXISTS idx_bookings_service ON bookings(service_id);
CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings(booking_date);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status);
CREATE INDEX IF NOT EXISTS idx_bookings_payment_status ON bookings(payment_status);

ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Freelancers can view own bookings" ON bookings
    FOR SELECT USING (freelancer_id IN (SELECT id FROM freelancers WHERE auth_user_id = auth.uid()));

CREATE POLICY "Freelancers can update own bookings" ON bookings
    FOR UPDATE USING (freelancer_id IN (SELECT id FROM freelancers WHERE auth_user_id = auth.uid()));

CREATE POLICY "Public can create bookings" ON bookings
    FOR INSERT WITH CHECK (true);

-- ============================================================================
-- 4. SOCIAL INTEGRATIONS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS social_integrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    freelancer_id UUID REFERENCES freelancers(id) ON DELETE CASCADE NOT NULL,
    
    -- Platform
    platform VARCHAR(50) NOT NULL,
    
    -- Connection Status
    is_active BOOLEAN DEFAULT false,
    is_configured BOOLEAN DEFAULT false,
    
    -- API Credentials
    access_token TEXT,
    refresh_token TEXT,
    token_expires_at TIMESTAMPTZ,
    
    -- Platform IDs
    platform_user_id VARCHAR(255),
    page_id VARCHAR(255),
    
    -- Webhook Configuration
    webhook_url TEXT,
    webhook_secret VARCHAR(255),
    webhook_verified BOOLEAN DEFAULT false,
    
    -- Auto-Response
    auto_response_enabled BOOLEAN DEFAULT true,
    auto_response_template TEXT DEFAULT 'Hi {name}! 👋 Thanks for reaching out. Book here: {booking_link}',
    
    -- Statistics
    messages_received INTEGER DEFAULT 0,
    auto_responses_sent INTEGER DEFAULT 0,
    bookings_from_platform INTEGER DEFAULT 0,
    
    -- Timestamps
    connected_at TIMESTAMPTZ,
    last_message_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_social_integrations_freelancer ON social_integrations(freelancer_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_social_integrations_unique ON social_integrations(freelancer_id, platform);

ALTER TABLE social_integrations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Freelancers can manage own integrations" ON social_integrations
    FOR ALL USING (freelancer_id IN (SELECT id FROM freelancers WHERE auth_user_id = auth.uid()));

-- ============================================================================
-- TRIGGERS & FUNCTIONS
-- ============================================================================

-- Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER freelancers_updated_at
    BEFORE UPDATE ON freelancers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER services_updated_at
    BEFORE UPDATE ON services
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER bookings_updated_at
    BEFORE UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER social_integrations_updated_at
    BEFORE UPDATE ON social_integrations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Update freelancer stats when bookings change
CREATE OR REPLACE FUNCTION update_freelancer_stats()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE freelancers
    SET 
        total_bookings = (SELECT COUNT(*) FROM bookings WHERE freelancer_id = NEW.freelancer_id AND payment_status = 'paid'),
        total_revenue = (SELECT COALESCE(SUM(total_amount), 0) FROM bookings WHERE freelancer_id = NEW.freelancer_id AND payment_status = 'paid')
    WHERE id = NEW.freelancer_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_freelancer_stats_trigger
    AFTER INSERT OR UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_freelancer_stats();

-- ============================================================================
-- SAMPLE DATA (FOR TESTING)
-- ============================================================================

-- Insert test freelancer
INSERT INTO freelancers (email, full_name, business_name, booking_slug, bio, is_active)
VALUES 
    ('jane@example.com', 'Jane Designer', 'Jane Creative Studio', 'jane-designer', 
     'Professional designer with 5+ years experience. Specializing in brand identity and web design.', true)
ON CONFLICT (email) DO NOTHING;

-- Insert test services for Jane
INSERT INTO services (freelancer_id, name, description, duration_minutes, price, deposit_percentage)
SELECT 
    f.id, 'Brand Design Package', 'Complete brand identity including logo and style guide', 
    120, 500.00, 10
FROM freelancers f WHERE f.email = 'jane@example.com'
ON CONFLICT DO NOTHING;

INSERT INTO services (freelancer_id, name, description, duration_minutes, price, deposit_percentage)
SELECT 
    f.id, 'Website Consultation', '1-hour consultation for your website project', 
    60, 150.00, 10
FROM freelancers f WHERE f.email = 'jane@example.com'
ON CONFLICT DO NOTHING;

-- Insert test social integrations
INSERT INTO social_integrations (freelancer_id, platform, is_active, auto_response_template)
SELECT 
    f.id, 
    platform,
    false,
    'Hi! 👋 Thanks for reaching out to Jane Creative Studio. Book your appointment here: https://yourbookingapp.com/book/jane-designer'
FROM freelancers f
CROSS JOIN (VALUES ('instagram'), ('whatsapp'), ('tiktok')) AS p(platform)
WHERE f.email = 'jane@example.com'
ON CONFLICT (freelancer_id, platform) DO NOTHING;

-- ============================================================================
-- VERIFY SETUP
-- ============================================================================

SELECT '✅ Setup Complete!' as status;

SELECT 'Freelancers:' as table_name, COUNT(*) as count FROM freelancers
UNION ALL
SELECT 'Services:', COUNT(*) FROM services
UNION ALL
SELECT 'Bookings:', COUNT(*) FROM bookings
UNION ALL
SELECT 'Social Integrations:', COUNT(*) FROM social_integrations;
