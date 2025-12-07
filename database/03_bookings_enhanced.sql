-- Enhanced Bookings Table - Extends the existing bookings table
-- Run this in Supabase SQL Editor AFTER 02_services.sql

-- Drop the old bookings table and recreate with enhanced schema
DROP TABLE IF EXISTS bookings CASCADE;

CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Relationships
    freelancer_id UUID REFERENCES freelancers(id) ON DELETE CASCADE NOT NULL,
    service_id UUID REFERENCES services(id) ON DELETE SET NULL,
    
    -- Booking Details (kept from original)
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
    payment_status VARCHAR(50) DEFAULT 'pending', -- pending, paid, failed, refunded
    payment_intent_id VARCHAR(255), -- Stripe Payment Intent ID
    payment_date TIMESTAMPTZ,
    
    -- Platform Fee (for future when we charge 1%)
    platform_fee_percentage DECIMAL(5, 2) DEFAULT 0.00, -- Currently 0%, will be 1% later
    platform_fee_amount DECIMAL(10, 2) DEFAULT 0.00,
    
    -- Booking Status
    status VARCHAR(50) DEFAULT 'pending', -- pending, confirmed, completed, cancelled
    
    -- Calendar Integration
    google_calendar_event_id VARCHAR(255),
    calendar_synced BOOLEAN DEFAULT false,
    
    -- Source Tracking (which social media platform)
    booking_source VARCHAR(50), -- instagram, whatsapp, tiktok, direct, etc.
    
    -- Notes
    client_notes TEXT,
    freelancer_notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_bookings_freelancer ON bookings(freelancer_id);
CREATE INDEX IF NOT EXISTS idx_bookings_service ON bookings(service_id);
CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings(booking_date);
CREATE INDEX IF NOT EXISTS idx_bookings_email ON bookings(client_email);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status);
CREATE INDEX IF NOT EXISTS idx_bookings_payment_status ON bookings(payment_status);
CREATE INDEX IF NOT EXISTS idx_bookings_created ON bookings(created_at DESC);

-- Composite index for freelancer's upcoming bookings
CREATE INDEX IF NOT EXISTS idx_bookings_freelancer_upcoming 
    ON bookings(freelancer_id, booking_date, status) 
    WHERE status IN ('pending', 'confirmed');

-- Enable Row Level Security
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Freelancers can view their own bookings
CREATE POLICY "Freelancers can view own bookings" ON bookings
    FOR SELECT
    USING (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

-- Freelancers can update their own bookings
CREATE POLICY "Freelancers can update own bookings" ON bookings
    FOR UPDATE
    USING (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

-- Public can insert bookings (for booking creation)
CREATE POLICY "Public can create bookings" ON bookings
    FOR INSERT
    WITH CHECK (true);

-- Public can view their own bookings by email
CREATE POLICY "Clients can view own bookings" ON bookings
    FOR SELECT
    USING (client_email = current_setting('request.jwt.claims', true)::json->>'email');

-- Automatic updated_at trigger
CREATE TRIGGER bookings_updated_at
    BEFORE UPDATE ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION update_freelancers_updated_at();

-- Trigger to update freelancer stats when booking is created/updated
CREATE OR REPLACE FUNCTION update_freelancer_stats()
RETURNS TRIGGER AS $$
BEGIN
    -- Update total bookings and revenue for the freelancer
    UPDATE freelancers
    SET 
        total_bookings = (
            SELECT COUNT(*) 
            FROM bookings 
            WHERE freelancer_id = NEW.freelancer_id 
            AND payment_status = 'paid'
        ),
        total_revenue = (
            SELECT COALESCE(SUM(total_amount), 0) 
            FROM bookings 
            WHERE freelancer_id = NEW.freelancer_id 
            AND payment_status = 'paid'
        )
    WHERE id = NEW.freelancer_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_freelancer_stats_trigger
    AFTER INSERT OR UPDATE ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION update_freelancer_stats();

-- Insert sample bookings
INSERT INTO bookings (
    freelancer_id, 
    service_id, 
    booking_date, 
    time_slot, 
    client_name, 
    client_email,
    total_amount,
    deposit_amount,
    payment_status,
    status,
    booking_source
)
SELECT 
    f.id,
    s.id,
    CURRENT_DATE + INTERVAL '3 days',
    '10:00',
    'Sarah Johnson',
    'sarah@example.com',
    s.price,
    s.deposit_amount,
    'paid',
    'confirmed',
    'instagram'
FROM freelancers f
JOIN services s ON s.freelancer_id = f.id
WHERE f.email = 'jane@example.com'
LIMIT 1
ON CONFLICT DO NOTHING;

-- Verify
SELECT 
    b.booking_date,
    b.time_slot,
    b.client_name,
    b.total_amount,
    b.deposit_amount,
    b.payment_status,
    b.status,
    f.full_name as freelancer,
    s.name as service
FROM bookings b
JOIN freelancers f ON b.freelancer_id = f.id
LEFT JOIN services s ON b.service_id = s.id
ORDER BY b.created_at DESC;
