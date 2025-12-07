-- Social Media Integrations Table
-- Stores configuration for Instagram, WhatsApp, TikTok auto-responses
-- Run this in Supabase SQL Editor AFTER 03_bookings_enhanced.sql

CREATE TABLE IF NOT EXISTS social_integrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    freelancer_id UUID REFERENCES freelancers(id) ON DELETE CASCADE NOT NULL,
    
    -- Platform
    platform VARCHAR(50) NOT NULL, -- instagram, whatsapp, tiktok, facebook
    
    -- Connection Status
    is_active BOOLEAN DEFAULT false,
    is_configured BOOLEAN DEFAULT false,
    
    -- API Credentials (encrypted in production)
    access_token TEXT,
    refresh_token TEXT,
    token_expires_at TIMESTAMPTZ,
    
    -- Platform-specific IDs
    platform_user_id VARCHAR(255), -- Instagram Business Account ID, WhatsApp Business Account ID, etc.
    page_id VARCHAR(255), -- For Facebook/Instagram
    
    -- Webhook Configuration
    webhook_url TEXT,
    webhook_secret VARCHAR(255),
    webhook_verified BOOLEAN DEFAULT false,
    
    -- Auto-Response Settings
    auto_response_enabled BOOLEAN DEFAULT true,
    auto_response_template TEXT DEFAULT 'Hi {name}! 👋 Thanks for reaching out. Book your appointment here: {booking_link}',
    
    -- Custom Fields (JSON for platform-specific settings)
    custom_settings JSONB DEFAULT '{}'::jsonb,
    
    -- Usage Statistics
    messages_received INTEGER DEFAULT 0,
    auto_responses_sent INTEGER DEFAULT 0,
    bookings_from_platform INTEGER DEFAULT 0,
    
    -- Timestamps
    connected_at TIMESTAMPTZ,
    last_message_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_social_integrations_freelancer ON social_integrations(freelancer_id);
CREATE INDEX IF NOT EXISTS idx_social_integrations_platform ON social_integrations(platform, is_active);
CREATE UNIQUE INDEX IF NOT EXISTS idx_social_integrations_unique 
    ON social_integrations(freelancer_id, platform);

-- Enable Row Level Security
ALTER TABLE social_integrations ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Freelancers can manage own integrations" ON social_integrations
    FOR ALL
    USING (
        freelancer_id IN (
            SELECT id FROM freelancers WHERE auth_user_id = auth.uid()
        )
    );

-- Automatic updated_at trigger
CREATE TRIGGER social_integrations_updated_at
    BEFORE UPDATE ON social_integrations
    FOR EACH ROW
    EXECUTE FUNCTION update_freelancers_updated_at();

-- Insert sample integrations for testing
INSERT INTO social_integrations (
    freelancer_id, 
    platform, 
    is_active, 
    is_configured,
    auto_response_enabled,
    auto_response_template
)
SELECT 
    f.id,
    platform,
    false,
    false,
    true,
    'Hi there! 👋 Thanks for reaching out to ' || f.business_name || '. Book your appointment instantly: https://yourbookingapp.com/book/' || f.booking_slug
FROM freelancers f
CROSS JOIN (VALUES ('instagram'), ('whatsapp'), ('tiktok')) AS platforms(platform)
WHERE f.email = 'jane@example.com'
ON CONFLICT (freelancer_id, platform) DO NOTHING;

-- Verify
SELECT 
    f.full_name,
    si.platform,
    si.is_active,
    si.auto_response_enabled,
    LEFT(si.auto_response_template, 50) || '...' as template_preview
FROM social_integrations si
JOIN freelancers f ON si.freelancer_id = f.id;
