# Payment Service - Quick Start Guide

## 🚀 Quick Setup (5 minutes)

### 1. Database Setup
```sql
CREATE DATABASE biopay_payment;
```

### 2. Environment Configuration
Copy `.env.example` to `.env` and update:
```bash
# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=biopay_payment
DB_USERNAME=postgres
DB_PASSWORD=your_password

# Stripe (Get from https://dashboard.stripe.com/test/apikeys)
STRIPE_API_KEY=sk_test_your_key_here
```

### 3. Run the Service
```bash
mvn spring-boot:run
```

The service starts on `http://localhost:8080`

---

## 🧪 Quick Test (Postman/cURL)

### 1. Health Check
```bash
curl http://localhost:8080/api/v1/health
```

### 2. Register User
```bash
curl -X POST http://localhost:8080/api/v1/users/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123",
    "firstName": "John",
    "lastName": "Doe",
    "phoneNumber": "+1234567890"
  }'
```

### 3. Login User
```bash
curl -X POST http://localhost:8080/api/v1/users/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

### 4. Register Merchant
```bash
curl -X POST http://localhost:8080/api/v1/merchants/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "merchant@example.com",
    "password": "password123",
    "businessName": "Test Store",
    "ownerName": "Jane Smith",
    "phoneNumber": "+1234567891"
  }'
```

---

## 📝 Common API Patterns

### Success Response
```json
{
  "success": true,
  "message": "Operation successful",
  "data": { ... },
  "timestamp": "2025-11-14T10:30:00"
}
```

### Error Response
```json
{
  "success": false,
  "message": "Error description",
  "data": null,
  "timestamp": "2025-11-14T10:30:00"
}
```

---

## 🔑 Stripe Test Cards

Use these in test mode:

| Card Number | Result |
|-------------|--------|
| 4242 4242 4242 4242 | Success |
| 4000 0000 0000 0002 | Decline |
| 4000 0000 0000 9995 | Insufficient funds |

**Expiry:** Any future date  
**CVC:** Any 3 digits  
**ZIP:** Any postal code

---

## 🔄 Typical User Flow

### For Customers (Users)
1. Register → `POST /users/register`
2. Login → `POST /users/login`
3. Link Card → `POST /users/{userId}/link-card`
4. Enroll Face (via Biometric Service)
5. Link Face ID → `POST /users/{userId}/link-face`
6. Ready to pay!

### For Merchants
1. Register → `POST /merchants/register`
2. Login → `POST /merchants/login`
3. Start Onboarding → `POST /merchants/{merchantId}/onboard`
4. Complete Stripe Connect (external)
5. Complete Onboarding → `POST /merchants/{merchantId}/complete-onboarding`
6. Enroll Face (via Biometric Service)
7. Link Face ID → `POST /merchants/{merchantId}/link-face`
8. Ready to receive payments!

### Payment Process
1. User initiates → `POST /payments/initiate?userId={id}`
2. Merchant scans face → Get face data
3. Verify & charge → `POST /payments/verify`
4. Payment complete!

### Withdrawal Process
1. Merchant requests → `POST /withdrawals/request?merchantId={id}`
2. System processes automatically
3. Money sent to merchant's bank

---

## 🐛 Troubleshooting

### "Database connection failed"
- Check PostgreSQL is running
- Verify DB credentials in `.env`
- Ensure database `biopay_payment` exists

### "Stripe error"
- Verify `STRIPE_API_KEY` in `.env`
- Check you're using test mode key (starts with `sk_test_`)
- Visit Stripe Dashboard for more details

### "Biometric service not available"
- Check `BIOMETRIC_SERVICE_URL` in `.env`
- Ensure biometric service is running
- Default: `http://localhost:8001`

---

## 📖 Full Documentation

- Service README: `README_SERVICE.md`
- Implementation Details: `IMPLEMENTATION_SUMMARY.md`
- API Base URL: `http://localhost:8080/api/v1`

---

## 🎯 Key Endpoints Reference

| Category | Endpoint | Method |
|----------|----------|--------|
| Health | `/health` | GET |
| User Register | `/users/register` | POST |
| User Login | `/users/login` | POST |
| Link Card | `/users/{userId}/link-card` | POST |
| Link Face | `/users/{userId}/link-face` | POST |
| Merchant Register | `/merchants/register` | POST |
| Merchant Login | `/merchants/login` | POST |
| Merchant Onboard | `/merchants/{merchantId}/onboard` | POST |
| Payment Initiate | `/payments/initiate?userId={id}` | POST |
| Payment Verify | `/payments/verify` | POST |
| Get Transactions | `/payments/user/{userId}` | GET |
| Request Withdrawal | `/withdrawals/request?merchantId={id}` | POST |
| Get Withdrawals | `/withdrawals/merchant/{merchantId}` | GET |

---

**Need Help?** Check the detailed documentation or contact the dev team!

To get your Stripe webhook secret (`STRIPE_WEBHOOK_SECRET`), follow these steps:

## 📍 Getting Stripe Webhook Secret

### **Step 1: Log into Stripe Dashboard**
Go to https://dashboard.stripe.com/test/webhooks (for test mode)

### **Step 2: Create a Webhook Endpoint**
1. Click **"Add endpoint"** or **"+ Add an endpoint"**
2. Enter your endpoint URL:
   - For local development: `http://localhost:8080/api/v1/webhooks/stripe`
   - For production: `https://yourdomain.com/api/v1/webhooks/stripe`

### **Step 3: Select Events to Listen**
Choose the events you want to receive (recommended for your payment service):
- `payment_intent.succeeded`
- `payment_intent.payment_failed`
- `charge.succeeded`
- `charge.failed`
- `charge.refunded`
- `account.updated` (for Stripe Connect)
- `transfer.created`
- `transfer.paid`
- `payout.paid`
- `payout.failed`

### **Step 4: Get the Webhook Secret**
1. After creating the endpoint, click on it
2. Click **"Reveal"** next to "Signing secret"
3. Copy the secret - it starts with `whsec_`
4. Example: `whsec_abcdef1234567890abcdef1234567890`

### **Step 5: Add to Your `.env` File**
```env
STRIPE_WEBHOOK_SECRET=whsec_your_actual_secret_here
```

## 🔍 Alternative: Find Existing Webhooks

If you already created webhooks:
1. Go to https://dashboard.stripe.com/test/webhooks
2. Click on your webhook endpoint
3. Scroll to **"Signing secret"**
4. Click **"Reveal"** to see the secret

## 🧪 For Local Testing with Stripe CLI

If testing locally, you can use **Stripe CLI**:

```bash
# Install Stripe CLI
# Windows: scoop install stripe
# Mac: brew install stripe/stripe-cli/stripe

# Login
stripe login

# Forward webhooks to local server
stripe listen --forward-to localhost:8080/api/v1/webhooks/stripe
```

This will output a webhook signing secret like:
```
Ready! Your webhook signing secret is whsec_abc123... (^C to quit)
```

Use this secret in your `.env` file for local development.

## 📝 Important Notes

- **Test mode** webhooks (starting with `whsec_test_`) only work with test API keys
- **Live mode** webhooks require live API keys
- Each webhook endpoint has its own unique secret
- Never commit the webhook secret to your repository

## 🔗 Quick Links

- Test Mode Webhooks: https://dashboard.stripe.com/test/webhooks
- Live Mode Webhooks: https://dashboard.stripe.com/webhooks
- Stripe CLI: https://stripe.com/docs/stripe-cli

The webhook secret is used to verify that webhook events are genuinely from Stripe and not from malicious sources!