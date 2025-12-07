# 💬 WhatsApp Business API Auto-Response Setup

## Overview
Connect WhatsApp Business to auto-send booking links when customers message you.

---

## Option 1: WhatsApp Business App (Easiest - Free)

### Step 1: Download WhatsApp Business
1. Download from Google Play or Apple App Store
2. Install and verify your business phone number
3. **Important:** Use a different number than personal WhatsApp

### Step 2: Set Up Business Profile
1. Open WhatsApp Business
2. Settings → Business Settings → Profile
3. Fill in:
   - Business name
   - Category (e.g., Consulting, Design)
   - Description
   - Address (optional)
   - Business hours

### Step 3: Configure Quick Replies
1. Settings → Business Tools → Quick Replies
2. Create quick reply for booking:
   - Shortcut: `/booking`
   - Message:
   ```
   Hi! 👋 Thanks for reaching out.
   
   Book your appointment instantly here:
   [Your booking link]
   
   Looking forward to working with you!
   ```

### Step 4: Set Up Away Message
1. Settings → Business Tools → Away Message
2. Toggle ON
3. Schedule: "Outside business hours"
4. Message:
   ```
   Thanks for your message! I'm currently offline.
   
   You can book instantly at any time:
   [Your booking link]
   
   I'll respond within 24 hours!
   ```

### Limitations of App-Only:
- ❌ Manual quick reply (not fully automatic)
- ❌ Single device only
- ✅ FREE
- ✅ Easy setup

---

## Option 2: WhatsApp Business API (Advanced - Automatic)

### Prerequisites
- Business Verification
- Facebook Business Manager account
- Dedicated phone number (not used for regular WhatsApp)

### Step 1: Get API Access

**Via Meta (Official)**
1. Go to: https://business.facebook.com
2. Create Business Account
3. Add WhatsApp → Get Started
4. Choose "WhatsApp Business API"
5. Complete business verification (3-5 days)

**Via Cloud API (Easier)**
1. Go to: https://developers.facebook.com/docs/whatsapp/cloud-api
2. Create developer app
3. Add WhatsApp product
4. Get test number instantly

### Step 2: Set Up Webhook

1. **Create Webhook Endpoint**
   - Your server: `https://your-app.vercel.app/api/webhook-whatsapp`
   
2. **Configure in Meta Dashboard**
   - WhatsApp → Configuration
   - Callback URL: Your webhook
   - Verify Token: Random string (e.g., `whatsapp_webhook_secret`)
   - Subscribe to: `messages`

### Step 3: Get Access Token

1. WhatsApp → API Setup
2. Copy "Temporary Access Token"
3. Save to your dashboard:
   - Integrations → WhatsApp → Paste Token

### Step 4: Set Up Auto-Response

**In Your Dashboard:**
1. Integrations → WhatsApp
2. Enable Auto-Response
3. Customize template:
   ```
   Hi {name}! 👋
   
   Thanks for reaching out on WhatsApp.
   
   📅 Book your appointment:
   {booking_link}
   
   See you soon!
   ```

### Step 5: Send Template Messages

WhatsApp requires pre-approved templates for automated messages:

1. **Create Template**
   - Meta Business → WhatsApp Templates
   - Create new template
   - Example:
   ```
   Hello {{1}},
   
   Thanks for your interest! Book your appointment here:
   {{2}}
   ```

2. **Submit for Approval**
   - Usually approved in 24 hours
   - Required for production use

---

## Webhook Code (Backend)

```javascript
// api/webhook-whatsapp.js
export default async function handler(req, res) {
  if (req.method === 'GET') {
    // Webhook verification
    const verify_token = req.query['hub.verify_token'];
    if (verify_token === process.env.WHATSAPP_VERIFY_TOKEN) {
      return res.status(200).send(req.query['hub.challenge']);
    }
    return res.status(403).send('Invalid verify token');
  }

  if (req.method === 'POST') {
    const { entry } = req.body;
    
    for (const e of entry) {
      for (const change of e.changes) {
        if (change.field === 'messages') {
          const message = change.value.messages[0];
          const from = message.from;
          const text = message.text.body;
          
          // Get freelancer and send auto-response
          // ... (your logic here)
          
          await sendWhatsAppMessage(from, autoResponseText);
        }
      }
    }
    
    return res.status(200).send('OK');
  }
}
```

---

## Pricing

### Free Tier (1000 messages/month)
- First 1,000 conversations: **FREE**
- Perfect for getting started

### Paid (After 1000/month)
- Business-initiated: $0.005 - $0.09/message
- User-initiated: **FREE**
- Still very cheap!

---

## Best Practices

### 1. Response Time
- Aim for <2 minutes during business hours
- Use away message outside hours

### 2. Personalization
- Use customer's name if available
- Mention their specific inquiry
- Keep tone friendly and professional

### 3. Don't Spam
- Only send relevant messages
- Respect opt-outs
- Follow WhatsApp Commerce Policy

### 4. Track Performance
- Messages received
- Booking link click rate
- Conversions to bookings
- Response time

---

## Example Auto-Response Flow

**Customer:** "Hi, I need a website designed"

**Auto-Response:**
```
Hi there! 👋

Thanks for reaching out about website design.

I'd love to help bring your vision to life!

📅 Check my packages and book a consultation:
https://your-app.com/book/your-name

⏱️ Average response time: 2 hours
💬 You can also call me at [your number]

Looking forward to working with you!
```

---

## Troubleshooting

### Messages not receiving?
- Check webhook URL is accessible
- Verify webhook subscription is active
- Ensure phone number is verified

### Can't send messages?
- Check access token is valid
- Verify template is approved
- Ensure within message window (24 hours)

### Error: "Template not approved"
- Re-submit template
- Ensure it follows WhatsApp guidelines
- No promotional content in automated messages

---

## Business Verification

**Required for Production:**
1. Business documents (tax ID, business license)
2. Website with privacy policy
3. 2-factor authentication
4. Processing time: 3-5 business days

**Benefits:**
- Green verified badge
- Higher message limits
- Access to all features
- Increased trust from customers

---

## Growth Tips

### Add to Your Bio
- "DM me on WhatsApp for instant booking: [Link]"

### Social Media Posts
- "Book via WhatsApp in 2 clicks 👇"

### Instagram Stories
- Swipe-up to WhatsApp
- "Quick booking link in bio"

### Client Communication
- "Prefer WhatsApp? Message me anytime!"

---

## Metrics to Track

📊 **Key Metrics:**
- Messages received per day
- Auto-response success rate
- Link click rate
- Booking conversion rate
- Average response time

🎯 **Goal:** 15-25% conversion from WhatsApp to bookings

---

## Next Steps

1. ✅ Set up WhatsApp Business account
2. ✅ Configure quick replies / API webhook
3. ✅ Test with friends
4. ✅ Add WhatsApp link to all marketing
5. ✅ Monitor and optimize!

---

**WhatsApp is powerful for bookings because:**
- ✅ 2 billion users worldwide
- ✅ 98% open rate (vs 20% email)
- ✅ Real-time conversations
- ✅ High trust factor
- ✅ Works everywhere

**Start capturing leads today! 🚀**
