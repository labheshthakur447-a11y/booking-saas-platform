-- Freelancers Table - Core user accounts for the platform
-- Run this in Supabase SQL Editor AFTER setup_database.sql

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
    stripe_account_id VARCHAR(255), -- For receiving payments
    stripe_onboarding_complete BOOLEAN DEFAULT false,
    payment_enabled BOOLEAN DEFAULT false,
    
    -- Social Media Integration Status
    instagram_connected BOOLEAN DEFAULT false,
    whatsapp_connected BOOLEAN DEFAULT false,
    tiktok_connected BOOLEAN DEFAULT false,
    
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

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_freelancers_slug ON freelancers(booking_slug);
CREATE INDEX IF NOT EXISTS idx_freelancers_email ON freelancers(email);
CREATE INDEX IF NOT EXISTS idx_freelancers_auth_user ON freelancers(auth_user_id);
CREATE INDEX IF NOT EXISTS idx_freelancers_active ON freelancers(is_active);

-- Enable Row Level Security
ALTER TABLE freelancers ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Freelancers can view and update their own profile
CREATE POLICY "Freelancers can view own profile" ON freelancers
    FOR SELECT
    USING (auth.uid() = auth_user_id);

CREATE POLICY "Freelancers can update own profile" ON freelancers
    FOR UPDATE
    USING (auth.uid() = auth_user_id);

-- Anyone can view active freelancer profiles (for booking pages)
CREATE POLICY "Public can view active freelancers" ON freelancers
    FOR SELECT
    USING (is_active = true);

-- Automatic updated_at trigger
CREATE OR REPLACE FUNCTION update_freelancers_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER freelancers_updated_at
    BEFORE UPDATE ON freelancers
    FOR EACH ROW
    EXECUTE FUNCTION update_freelancers_updated_at();

-- Insert sample freelancer for testing
INSERT INTO freelancers (email, full_name, business_name, booking_slug, bio)
VALUES 
    ('jane@example.com', 'Jane Designer', 'Jane Creative Studio', 'jane-designer', 'Professional graphic designer specializing in brand identity and web design. 5+ years experience.'),
    ('mike@example.com', 'Mike Photographer', 'Mike Photos', 'mike-photos', 'Wedding and portrait photographer capturing your special moments.')
ON CONFLICT (email) DO NOTHING;

-- Verify
SELECT id, email, full_name, booking_slug, is_active FROM freelancers;
