# 🎨 Vibrant Booking App - Setup Guide

## 📋 Database Setup (Required First!)

Before using the app, you need to create the `bookings` table in your Supabase database.

### Steps:

1. **Go to Supabase Dashboard**
   - Visit: https://babweqxvezwltxtyqjmx.supabase.co
   - Log in to your account

2. **Open SQL Editor**
   - In the left sidebar, click on "SQL Editor"
   - Click "New Query"

3. **Run the SQL Script**
   - Open the file `setup_database.sql` in this folder
   - Copy all the SQL code
   - Paste it into the Supabase SQL Editor
   - Click "Run" button

4. **Verify Table Creation**
   - Go to "Table Editor" in the left sidebar
   - You should see a `bookings` table with sample data

## 🚀 Running the App

1. **Open the App**
   - Simply open `index.html` in your web browser
   - Or use a local server (recommended for best experience)

2. **Test a Booking**
   - Fill in all the form fields
   - Click "🚀 Book & Pay Deposit"
   - You should see confetti and a success message!

3. **Verify in Supabase**
   - Go back to Supabase → Table Editor → bookings
   - Your new booking should appear in the table

## ✨ Features

### Visual Design
- 🎨 **Vibrant Gradients**: Purple-to-pink gradient background
- 💎 **Glassmorphism**: Frosted glass effect on the form container
- ⭐ **Floating Particles**: Animated background elements
- 🎯 **Modern Typography**: Google Fonts (Outfit)

### Animations
- 🎊 **Confetti Celebration**: Triggers on successful booking
- 🌊 **Smooth Transitions**: All interactions feel fluid
- ✨ **Hover Effects**: Interactive button and input states
- 📱 **Responsive Design**: Works on mobile and desktop

### Database Features
- 💾 **Supabase Integration**: Real-time data persistence
- 🔒 **Row Level Security**: Secure public access policies
- 📊 **Indexed Queries**: Fast performance
- ⏰ **Auto Timestamps**: Tracks creation and updates

## 🐛 Troubleshooting

### Error: "bookings table doesn't exist"
- Make sure you ran the SQL script in Supabase SQL Editor
- Check the Table Editor to confirm the table was created

### Error: "Permission denied"
- Verify Row Level Security policies are enabled
- Check that public insert/select policies exist

### Booking not saving
- Check browser console (F12) for error messages
- Verify your Supabase URL and API key are correct in `index.html`

## 📊 Database Schema

```
bookings
├── id (BIGSERIAL) - Primary key
├── booking_date (DATE) - Appointment date
├── time_slot (VARCHAR) - Time slot (e.g., "10:00")
├── client_name (VARCHAR) - Client's full name
├── client_email (VARCHAR) - Client's email
├── status (VARCHAR) - Booking status (pending/confirmed/cancelled)
├── created_at (TIMESTAMPTZ) - Auto-generated timestamp
└── updated_at (TIMESTAMPTZ) - Auto-updated timestamp
```

## 🎉 Enjoy Your Vibrant Booking App!

The app is now ready to use. Every booking will be saved to your Supabase database with beautiful animations and a delightful user experience!
