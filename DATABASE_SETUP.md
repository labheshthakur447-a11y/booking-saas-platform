# 📊 Database Setup Guide

## Quick Setup

### Step 1: Open Supabase SQL Editor
1. Go to: https://babweqxvezwltxtyqjmx.supabase.co
2. Log in to your account
3. Click **"SQL Editor"** in the left sidebar
4. Click **"New Query"**

### Step 2: Run the Setup Script
1. Open `setup_database.sql` in this project
2. Copy **ALL** the SQL code (Ctrl+A, Ctrl+C)
3. Paste into Supabase SQL Editor
4. Click **"Run"** button (or press Ctrl+Enter)

### Step 3: Verify
You should see a success message showing table counts:
```
✅ Setup Complete!

Freelancers: 1
Services: 2
Bookings: 0
Social Integrations: 3
```

### Step 4: Check Table Editor
1. Go to **"Table Editor"** in sidebar
2. You should see 4 new tables:
   - `freelancers` - User accounts
   - `services` - Service offerings
   - `bookings` - Booking records
   - `social_integrations` - Instagram/WhatsApp/TikTok config

## Database Schema Overview

### 🧑‍💼 Freelancers Table
Stores freelancer accounts and profiles.

**Key Fields:**
- `email`, `full_name`, `business_name`
- `booking_slug` - Unique URL (e.g., "jane-designer")
- `stripe_account_id` - For receiving payments
- `total_bookings`, `total_revenue` - Auto-calculated stats
- Social media connection status (instagram, whatsapp, tiktok)

### 💼 Services Table
Freelancer service offerings with pricing.

**Key Fields:**
- `name`, `description`, `duration_minutes`
- `price` - Full service price
- `deposit_percentage` - Default 10%
- `deposit_amount` - Auto-calculated (10% of price)

### 📅 Bookings Table
Customer bookings with payment tracking.

**Key Fields:**
- `booking_date`, `time_slot`
- `client_name`, `client_email`
- `total_amount`, `deposit_amount`
- `payment_status` - pending, paid, failed, refunded
- `payment_intent_id` - Stripe Payment Intent
- `platform_fee_percentage` - **0% now, 1% later**
- `booking_source` - Track which social media platform

### 🔗 Social Integrations Table
Instagram, WhatsApp, TikTok integration settings.

**Key Fields:**
- `platform` - instagram, whatsapp, tiktok
- `is_active`, `is_configured`
- `auto_response_template` - Customizable message
- `messages_received`, `auto_responses_sent` - Analytics

## Sample Data

The setup creates a test freelancer:

**Email:** jane@example.com  
**Business:** Jane Creative Studio  
**Booking URL:** /book/jane-designer  
**Services:**
- Brand Design Package ($500, 10% deposit = $50)
- Website Consultation ($150, 10% deposit = $15)

## Security Features

✅ **Row Level Security (RLS)** enabled on all tables  
✅ Freelancers can only view/edit their own data  
✅ Public can create bookings and view active freelancers  
✅ Auto-updating timestamps on all tables  
✅ Cascade deletes (deleting freelancer removes their data)

## Next Steps

After database setup:
1. ✅ Test booking form with new schema
2. ✅ Build freelancer dashboard
3. ✅ Integrate Stripe payments
4. ✅ Set up social media webhooks

---

**Questions?** Check the main README.md for troubleshooting.
