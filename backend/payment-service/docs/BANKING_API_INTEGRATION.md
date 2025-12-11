# Banking API Integration Guide

## Overview

The BioPay Payment Service now fully integrates with the NextGen Banking System API for secure payment processing. This document explains the payment flow, platform fee handling, and configuration requirements.

---

## Payment Flow

### 1. Payment Initiation
When a user initiates a payment:
- User's card and face enrollment are validated
- Merchant's card linkage is verified
- A pending transaction record is created
- Session ID is returned for biometric verification

### 2. Payment Verification and Processing

The payment is processed in **3 steps**:

#### Step 1: User to Merchant Transfer (Full Amount)
```
User Card → Merchant Card (100% of amount)
```
- Uses Banking API: `POST /api/external/transfer`
- Transfers the **full transaction amount** from user to merchant
- Uses payment tokens obtained during card linking

#### Step 2: Platform Fee Transfer (3%)
```
Merchant Card → BioPay Platform Card (3% of amount)
```
- Uses Banking API: `POST /api/external/transfer`
- Transfers **3% platform fee** from merchant to BioPay platform account
- Description: "BioPay Platform Fee (3%) - Transaction: {transactionId}"
- If platform token is not configured, a warning is logged

#### Step 3: Update Balances
- Transaction status set to `COMPLETED`
- Merchant balance updated with **net amount (97%)**
- Transaction completion timestamp recorded

### Example Payment Breakdown

**Transaction Amount: 10,000 LKR**

1. User pays: **10,000 LKR** (deducted from user's card)
2. Merchant receives initially: **10,000 LKR**
3. Platform fee collected: **300 LKR** (transferred from merchant to BioPay)
4. Merchant net balance: **9,700 LKR**

---

## Refund Flow

When a transaction is refunded:

#### Step 1: Platform Fee Return
```
BioPay Platform Card → Merchant Card (3% of original amount)
```
- Returns the platform fee to merchant first
- Uses Banking API transfer

#### Step 2: Full Refund to User
```
Merchant Card → User Card (100% of original amount)
```
- Returns the full transaction amount to user
- Merchant balance is reduced by net amount (97%)

---

## Configuration

### BioPay Platform Account Setup

**1. Create Platform Account in Banking System**

The Banking System already has a pre-configured platform account:
- Username: `biopay_platform`
- Password: `biopay123`
- Role: user
- Initial Balance: 1,000,000 LKR

**2. Link Platform Account Card**

You need to obtain the payment token for the BioPay platform account card:

```bash
# Step 1: Get card details from Banking System
# (Requires admin login and retrieving user details)

# Step 2: Verify card and get payment token
POST http://localhost:5000/api/external/verify-card
Content-Type: application/json

{
  "cardNumber": "PLATFORM_CARD_NUMBER",
  "cvv": "PLATFORM_CVV",
  "expiry": "PLATFORM_EXPIRY"
}

# Response:
{
  "paymentToken": "550e8400-e29b-41d4-a716-446655440000"
}
```

**3. Configure Payment Service**

Add the platform payment token to your environment or `application.yml`:

```yaml
app:
  banking-service:
    platform-payment-token: "550e8400-e29b-41d4-a716-446655440000"
```

Or set environment variable:
```bash
export BIOPAY_PLATFORM_TOKEN="550e8400-e29b-41d4-a716-446655440000"
```

### Important Notes

- **Payment tokens are permanent** and do not expire
- Once obtained, tokens remain valid until manually deleted
- If platform token is not configured:
  - Payments still process successfully
  - Platform fees are not collected
  - Warnings are logged for reconciliation

---

## API Endpoints Used

### Banking System APIs

#### 1. Verify Card and Get Token
```http
POST /api/external/verify-card
Content-Type: application/json

{
  "cardNumber": "4532123456789012",
  "cvv": "123",
  "expiry": "12/28"
}
```

**Response:**
```json
{
  "paymentToken": "550e8400-e29b-41d4-a716-446655440000"
}
```

#### 2. Transfer Funds
```http
POST /api/external/transfer
Content-Type: application/json

{
  "senderToken": "550e8400-e29b-41d4-a716-446655440000",
  "receiverToken": "550e8400-e29b-41d4-a716-446655440001",
  "amount": 5000,
  "description": "Payment description"
}
```

**Response:**
```json
{
  "message": "Transfer Successful",
  "transactionId": "660e8400-e29b-41d4-a716-446655440002"
}
```

---

## Error Handling

### Payment Failures

1. **User to Merchant Transfer Fails**
   - Transaction status: `FAILED`
   - Failure reason: "Payment transfer from user to merchant failed"
   - No platform fee is collected
   - No merchant balance update

2. **Platform Fee Transfer Fails**
   - Transaction continues and marked as `COMPLETED`
   - Warning logged for reconciliation
   - Merchant still receives net amount in balance update
   - Manual reconciliation may be needed

### Refund Failures

1. **Platform Fee Refund Fails**
   - Warning logged
   - Full refund to user still attempted
   - Manual reconciliation may be needed

2. **User Refund Fails**
   - Exception thrown: `PaymentProcessingException`
   - Transaction remains in `COMPLETED` state
   - Merchant balance not updated

---

## Token Management

### User Payment Tokens
- Obtained when user links card via `/users/{userId}/link-card`
- Stored in `User.stripeCustomerId` field (reused)
- Required for all user-initiated payments
- Permanent and do not expire

### Merchant Payment Tokens
- Obtained when merchant links card via `/merchants/{merchantId}/link-card`
- Stored in `Merchant.stripeAccountId` field (reused)
- Required for receiving payments and refunds
- Permanent and do not expire

### Platform Payment Token
- Obtained by verifying BioPay platform account card
- Configured in `application.yml`
- Required for collecting platform fees
- **Permanent and does not expire**

---

## Monitoring and Reconciliation

### Logging

All payment operations are logged with:
- Transaction ID
- Amount details (total, net, platform fee)
- Transfer success/failure status
- Token validation results

### Key Log Messages

**Successful Payment:**
```
Payment completed successfully: {txId} (Amount: 10000 LKR, Merchant Net: 9700 LKR, Platform Fee: 300 LKR)
```

**Platform Fee Transfer Failed:**
```
Platform fee transfer failed for transaction: {txId}. Fee amount: 300 LKR
```

**Platform Token Not Configured:**
```
BioPay platform payment token not configured. Platform fee of 300 LKR not collected for transaction: {txId}
```

### Reconciliation Queries

To check platform balance in Banking System:
1. Login as admin to Banking System
2. Get BioPay platform user details
3. Check card balance

To verify platform fees collected:
1. Review transaction logs for successful platform fee transfers
2. Sum all platform fees from completed transactions
3. Compare with BioPay platform account balance

---

## Testing

### Test Credentials (Banking System)

**BioPay Platform Account:**
- Username: `biopay_platform`
- Password: `biopay123`

**Test User:**
- Username: `john_doe`
- Password: `user123`
- Balance: 50,000 LKR

### Test Scenario

1. **Setup Platform Token:**
   ```bash
   # Get platform card details (requires admin access to Banking System)
   # Verify card and obtain payment token
   # Configure token in Payment Service
   ```

2. **Create Test Payment:**
   ```bash
   # Initiate payment: 10,000 LKR
   POST /api/v1/payments/initiate?userId=1
   {
     "merchantId": 1,
     "amount": 10000,
     "currency": "LKR",
     "description": "Test payment"
   }
   ```

3. **Verify Payment:**
   ```bash
   POST /api/v1/payments/verify
   {
     "transactionId": "...",
     "faceData": "base64_encoded_face_image"
   }
   ```

4. **Check Results:**
   - User balance: 40,000 LKR (50,000 - 10,000)
   - Merchant balance: +9,700 LKR
   - Platform balance: +300 LKR
   - Transaction status: COMPLETED

---

## Security Considerations

1. **Payment Tokens:**
   - Never log full payment tokens
   - Store securely in database
   - Rotate platform token regularly

2. **Card Details:**
   - Never stored in Payment Service
   - Only payment tokens are stored
   - Card verification done by Banking System

3. **Transaction Integrity:**
   - All transfers logged
   - Failed transfers do not update balances
   - Atomic transaction updates

---

## Future Improvements

1. **Token Validation:**
   - Periodic validation of stored tokens
   - Automatic re-linking for invalid tokens

2. **Reconciliation Dashboard:**
   - Show platform fees collected
   - Compare with BioPay platform account balance
   - Highlight discrepancies

3. **Fee Configuration:**
   - Make platform fee percentage configurable
   - Support different fee tiers

4. **Retry Mechanism:**
   - Retry failed platform fee transfers
   - Queue for manual processing

---

## Support

For issues or questions:
- Check logs for detailed error messages
- Verify Banking System is running on `http://localhost:5000`
- Ensure platform token is configured and not expired
- Review transaction status in database

**Related Documentation:**
- `API_DOCUMENTATION_BANKING.md` - Banking System API reference
- `IMPLEMENTATION_SUMMARY.md` - Payment Service architecture
- `QUICK_START.md` - Quick setup guide
