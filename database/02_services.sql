-- Services Table - Freelancer service offerings
-- Run this in Supabase SQL Editor AFTER 01_freelancers.sql

CREATE TABLE IF NOT EXISTS services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    freelancer_id UUID REFERENCES freelancers(id) ON DELETE CASCADE NOT NULL,
    
    -- Service Details
    name VARCHAR(255) NOT NULL,
    description TEXT,
    duration_minutes INTEGER NOT NULL DEFAULT 60, -- Default 1 hour
    
    -- Pricing
    price DECIMAL(10, 2) NOT NULL, -- Full price
    deposit_percentage INTEGER DEFAULT 10, -- Default 10% deposit
    deposit_amount DECIMAL(10, 2) GENERATED ALWAYS AS (price * deposit_percentage / 100.0) STORED,
    
    -- Currency
    currency VARCHAR(3) DEFAULT 'USD',
    
    -- Availability
    is_active BOOLEAN DEFAULT true,
    
    -- Display Order
    display_order INTEGER DEFAULT 0,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_services_freelancer ON services(freelancer_id);
CREATE INDEX IF NOT EXISTS idx_services_active ON services(is_active, freelancer_id);
CREATE INDEX IF NOT EXISTS idx_services_order ON services(freelancer_id, display_order);

-- Enable Row Level Security
ALTER TABLE services ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Freelancers can manage their own services
CREATE POLICY "Freelancers can view own services" ON services
    FOR SELECT
    USING (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

CREATE POLICY "Freelancers can insert own services" ON services
    FOR INSERT
    WITH CHECK (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

CREATE POLICY "Freelancers can update own services" ON services
    FOR UPDATE
    USING (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

CREATE POLICY "Freelancers can delete own services" ON services
    FOR DELETE
    USING (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

-- Public can view active services
CREATE POLICY "Public can view active services" ON services
    FOR SELECT
    USING (is_active = true);

-- Automatic updated_at trigger
CREATE TRIGGER services_updated_at
    BEFORE UPDATE ON services
    FOR EACH ROW
    EXECUTE FUNCTION update_freelancers_updated_at();

-- Insert sample services
INSERT INTO services (freelancer_id, name, description, duration_minutes, price, deposit_percentage)
SELECT 
    f.id,
    service_name,
    service_desc,
    duration,
    price,
    10 -- 10% deposit
FROM freelancers f
CROSS JOIN (
    VALUES 
        ('Brand Design Package', 'Complete brand identity including logo, colors, and style guide', 120, 500.00),
        ('Website Design Consultation', '1-on-1 consultation for your website redesign project', 60, 150.00),
        ('Social Media Graphics', 'Custom graphics package for social media posts', 90, 250.00)
) AS s(service_name, service_desc, duration, price)
WHERE f.email = 'jane@example.com'
ON CONFLICT DO NOTHING;

-- Verify
SELECT 
    s.name, 
    s.price, 
    s.deposit_amount,
    s.duration_minutes,
    f.full_name as freelancer
FROM services s
JOIN freelancers f ON s.freelancer_id = f.id;
