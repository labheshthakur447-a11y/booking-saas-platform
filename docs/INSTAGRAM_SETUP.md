# 📱 Instagram DM Auto-Response Setup Guide

## Overview
Configure your Instagram Business Account to automatically send booking links when someone DMs you.

---

## Prerequisites
- Instagram Business Account
- Facebook Business Page (linked to Instagram)
- Meta Developer Account (free)

---

## Step 1: Convert to Instagram Business Account

1. **Open Instagram App**
   - Go to your profile
   - Tap the hamburger menu (≡)
   - Settings → Account

2. **Switch to Professional Account**
   - Tap "Switch to Professional Account"
   - Choose "Business"
   - Select category (e.g., "Consulting", "Designer")
   - Skip contact options for now

3. **Verify Business**
   - Complete your business profile
   - Add business email

---

## Step 2: Create & Link Facebook Page

1. **Create Facebook Business Page**
   - Go to: https://www.facebook.com/pages/create
   - Choose "Business or Brand"
   - Fill in your business info
   - Upload profile/cover photos

2. **Link to Instagram**
   - Facebook Page → Settings
   - Instagram → Connect Account
   - Login to your Instagram Business account
   - Authorize connection

---

## Step 3: Set Up Meta Developer App

1. **Create Developer Account**
   - Go to: https://developers.facebook.com
   - Click "Get Started"
   - Complete registration

2. **Create New App**
   - Dashboard → Create App
   - Choose "Business" type
   - Fill in details:
     - App Name: "[Your Business] Booking Bot"
     - Contact Email: your@email.com
   - Create App ID

3. **Add Instagram Messaging**
   - App Dashboard → Add Product
   - Find "Instagram" → Set Up
   - Find "Messenger" → Set Up

---

## Step 4: Configure Webhooks

1. **Add Webhook URL**
   - In Meta App Dashboard
   - Instagram → Settings
   - Webhooks → Add Callback URL
   - **Callback URL:** `https://your-app.vercel.app/api/webhook-instagram`
   - **Verify Token:** Create a random string (e.g., `booking_webhook_secret_123`)

2. **Subscribe to Events**
   - Check these boxes:
     - ✅ messages
     - ✅ messaging_postbacks
     - ✅ message_deliveries
   - Save

3. **Get Page Access Token**
   - Tools → Access Token Tool
   - Select your Facebook Page
   - Copy the token (starts with `EAA...`)
   - **Save this securely!**

---

## Step 5: Set Up Auto-Response in Dashboard

1. **Open Your Freelancer Dashboard**
   - Go to Integrations tab
   - Click "Connect Instagram"

2. **Enter Configuration**
   - Paste Page Access Token
   - Customize auto-response template:
   ```
   Hi {name}! 👋 Thanks for reaching out.
   
   I'd love to work with you! Book your appointment instantly:
   {booking_link}
   
   Looking forward to connecting!
   ```

3. **Save & Test**
   - Click "Save Configuration"
   - Status should show "✅ Connected"

---

## Step 6: Test the Integration

1. **Send Test DM**
   - From another Instagram account, DM your business account
   - Type: "Hi, I'm interested in your services"

2. **Verify Auto-Response**
   - You should receive an instant reply
   - Reply should include your booking link
   - Click link to verify it works

3. **Check Dashboard**
   - Go to Integrations tab
   - See stats: Messages Received, Auto-Responses Sent

---

## Auto-Response Examples

### For Designers
```
Hey {name}! 🎨

Thanks for the DM! I'm currently booking design projects.

📅 Check my availability & book instantly:
{booking_link}

Can't wait to bring your vision to life!
```

### For Consultants
```
Hi {name}! 💼

Thanks for reaching out about consulting.

Let's schedule a call! Book your free 30-min consultation:
{booking_link}

Looking forward to helping you grow!
```

### For Photographers
```
Hello {name}! 📸

Excited to capture your special moments!

See my packages & book your session:
{booking_link}

Can't wait to work with you!
```

---

## Troubleshooting

### Auto-response not sending?
- Verify webhook callback URL is correct
- Check Page Access Token hasn't expired
- Ensure app is approved by Meta (for production)

### Error: "Webhook verification failed"
- Double-check verify token matches
- Ensure webhook URL is HTTPS
- Test webhook endpoint manually

### Messages not triggering webhook?
- Make sure you subscribed to "messages" event
- Check app is in development/live mode
- Verify Instagram account is connected to Facebook Page

---

## Important Notes

### Rate Limits
- Instagram allows 200 messages/hour
- Don't spam - only respond to genuine inquiries
- Keep responses personalized

### Meta App Review (Required for Production)
After testing, you must submit for review:
1. App Dashboard → App Review
2. Submit "pages_messaging" permission
3. Provide demo video and privacy policy
4. Wait 3-5 business days

### Privacy & Compliance
- Add Privacy Policy to your website
- Mention that you use automated responses
- Allow users to opt-out
- Don't store messages longer than needed

---

## Advanced: Keyword Detection

Want to only auto-respond to specific keywords? Update your webhook logic:

```javascript
// Only respond if message contains booking-related keywords
const keywords = ['booking', 'appointment', 'schedule', 'interested', 'price'];
const hasKeyword = keywords.some(kw => message.toLowerCase().includes(kw));

if (hasKeyword) {
  // Send auto-response with booking link
}
```

---

## Metrics to Track

Once live, monitor:
- 📊 DMs received per day
- 📨 Auto-responses sent
- 🔗 Booking link clicks
- 💰 Bookings converted from Instagram
- 📈 Response time (should be <1 minute)

**Goal:** Convert 10-20% of Instagram DMs into bookings!

---

## Next Steps

1. ✅ Complete Instagram setup
2. ✅ Test with friends
3. ✅ Add to Instagram bio: "DM me 'BOOK' for instant scheduling"
4. ✅ Promote on Stories
5. ✅ Watch bookings roll in! 🚀

---

**Need help?** Check Meta's official docs: https://developers.facebook.com/docs/instagram-api
