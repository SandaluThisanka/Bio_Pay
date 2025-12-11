# Payment System Update Summary

## Overview

The BioPay Payment Service has been updated to fully integrate with the NextGen Banking System API and implement proper 3% platform fee handling.

---

## Changes Made

### 1. Configuration Updates

**File:** `src/main/resources/application.yml`

Added Banking Service configuration:
```yaml
app:
  banking-service:
    base-url: ${BANKING_SERVICE_URL:http://localhost:5000}
    timeout: ${BANKING_SERVICE_TIMEOUT:10000}
    platform-payment-token: ${BIOPAY_PLATFORM_TOKEN:}
```

### 2. Banking Service Client Enhancement

**File:** `src/main/java/com/biopay/paymentservice/service/BankingServiceClient.java`

**Changes:**
- Added `platformPaymentToken` configuration field
- Added `getPlatformPaymentToken()` method to retrieve platform token
- Existing methods remain unchanged:
  - `verifyCardAndGetToken()` - Validates card and returns payment token
  - `transferMoney()` - Transfers funds between payment tokens

### 3. Payment Service Logic Update

**File:** `src/main/java/com/biopay/paymentservice/service/PaymentService.java`

#### Payment Verification (verifyAndCharge method)

**Previous Flow:**
1. Transfer full amount from user to merchant
2. Update merchant balance with 97% (3% fee calculated but not collected)

**Updated Flow:**
1. **Step 1:** Transfer full amount from user to merchant via Banking API
2. **Step 2:** Transfer 3% platform fee from merchant to BioPay platform account
3. **Step 3:** Update merchant balance with 97% net amount

**Key Changes:**
```java
// Step 1: User to Merchant (Full Amount)
Boolean userToMerchantSuccess = bankingServiceClient.transferMoney(
    userToken, merchantToken, transaction.getAmount(), description
);

// Step 2: Platform Fee Collection (3%)
BigDecimal platformFee = transaction.getAmount().multiply(BigDecimal.valueOf(0.03));
Boolean platformFeeSuccess = bankingServiceClient.transferMoney(
    merchantToken, platformToken, platformFee, 
    "BioPay Platform Fee (3%) - Transaction: " + transactionId
);

// Step 3: Update Balances
BigDecimal merchantNetAmount = transaction.getAmount().multiply(BigDecimal.valueOf(0.97));
merchantService.updateBalance(merchantId, merchantNetAmount);
```

**Error Handling:**
- If user-to-merchant transfer fails → Transaction marked as FAILED
- If platform fee transfer fails → Transaction still completes, warning logged
- Detailed logging for reconciliation

#### Refund Processing (refundTransaction method)

**Updated Flow:**
1. **Step 1:** Return 3% platform fee from BioPay platform to merchant
2. **Step 2:** Return full amount from merchant to user
3. Update merchant balance (subtract net amount)

**Key Changes:**
```java
// Step 1: Platform Fee Refund
BigDecimal platformFee = transaction.getAmount().multiply(BigDecimal.valueOf(0.03));
Boolean platformFeeRefundSuccess = bankingServiceClient.transferMoney(
    platformToken, merchantToken, platformFee,
    "BioPay Platform Fee Refund (3%) - Transaction: " + transactionId
);

// Step 2: Full Refund to User
Boolean refundSuccess = bankingServiceClient.transferMoney(
    merchantToken, userToken, transaction.getAmount(),
    "Refund: " + reason
);
```

---

## Banking API Integration

### APIs Used

#### 1. Verify Card and Get Token
```http
POST http://localhost:5000/api/external/verify-card
Content-Type: application/json

{
  "cardNumber": "4532123456789012",
  "cvv": "123",
  "expiry": "12/28"
}

Response:
{
  "paymentToken": "550e8400-e29b-41d4-a716-446655440000"
}
```

#### 2. Transfer Funds
```http
POST http://localhost:5000/api/external/transfer
Content-Type: application/json

{
  "senderToken": "550e8400-e29b-41d4-a716-446655440000",
  "receiverToken": "550e8400-e29b-41d4-a716-446655440001",
  "amount": 5000,
  "description": "Payment description"
}

Response:
{
  "message": "Transfer Successful",
  "transactionId": "660e8400-e29b-41d4-a716-446655440002"
}
```

---

## Setup Requirements

### 1. BioPay Platform Account

**Pre-configured in Banking System:**
- Username: `biopay_platform`
- Password: `biopay123`
- Initial Balance: 1,000,000 LKR

### 2. Obtain Platform Payment Token

**Option A: Manual Setup**
1. Login to Banking System as admin
2. Get BioPay platform user ID
3. Retrieve platform card details (card number, CVV, expiry)
4. Call `/api/external/verify-card` to get payment token
5. Configure token in Payment Service

**Option B: Use Setup Script**

**PowerShell (Windows):**
```powershell
cd backend/payment-service/scripts
.\setup-platform-token.ps1
```

**Bash (Linux/Mac):**
```bash
cd backend/payment-service/scripts
chmod +x setup-platform-token.sh
./setup-platform-token.sh
```

### 3. Configure Payment Service

**Option A: Environment Variable**
```bash
# PowerShell
$env:BIOPAY_PLATFORM_TOKEN = "550e8400-e29b-41d4-a716-446655440000"

# Bash
export BIOPAY_PLATFORM_TOKEN="550e8400-e29b-41d4-a716-446655440000"
```

**Option B: Application YAML**
```yaml
app:
  banking-service:
    platform-payment-token: "550e8400-e29b-41d4-a716-446655440000"
```

---

## Payment Flow Example

### Scenario: User pays 10,000 LKR to Merchant

**Initial State:**
- User Balance: 50,000 LKR
- Merchant Balance: 0 LKR
- Platform Balance: 1,000,000 LKR

**Step 1: User → Merchant (Full Amount)**
```
Transfer: 10,000 LKR
User Balance: 40,000 LKR
Merchant Balance: 10,000 LKR
```

**Step 2: Merchant → Platform (3% Fee)**
```
Transfer: 300 LKR (3% of 10,000)
Merchant Balance: 9,700 LKR
Platform Balance: 1,000,300 LKR
```

**Final State:**
- User Balance: 40,000 LKR (-10,000)
- Merchant Balance: 9,700 LKR (+9,700)
- Platform Balance: 1,000,300 LKR (+300)

**Merchant Receivable in BioPay System:** 9,700 LKR

---

## Important Notes

### Token Persistence
- Payment tokens are **permanent** and do not expire (Banking API)
- Platform token remains valid until manually deleted
- Store platform token securely for production use

### Error Handling
- If platform fee transfer fails, transaction still completes
- Warning is logged for manual reconciliation
- Monitor logs for failed platform fee transfers

### Reconciliation
To verify platform fees collected:
1. Sum all completed transactions
2. Calculate 3% of total
3. Compare with BioPay platform account balance in Banking System

---

## Testing

### Test Payment Flow

1. **Setup:**
   - Ensure Banking System is running on `http://localhost:5000`
   - Configure platform payment token
   - Have test user with linked card
   - Have test merchant with linked card

2. **Initiate Payment:**
```bash
POST http://localhost:8080/api/v1/payments/initiate?userId=1
{
  "merchantId": 1,
  "amount": 10000,
  "currency": "LKR",
  "description": "Test payment"
}
```

3. **Verify Payment:**
```bash
POST http://localhost:8080/api/v1/payments/verify
{
  "transactionId": "...",
  "faceData": "base64_encoded_face_image"
}
```

4. **Verify Results:**
   - Check transaction status: COMPLETED
   - Check merchant balance: +9,700 LKR
   - Check platform balance in Banking System: +300 LKR
   - Review logs for transfer confirmations

---

## Documentation Files

### New Files Created

1. **BANKING_API_INTEGRATION.md**
   - Comprehensive guide to Banking API integration
   - Payment flow details
   - Configuration instructions
   - Testing scenarios
   - Troubleshooting guide

2. **scripts/setup-platform-token.sh**
   - Bash script for Linux/Mac
   - Interactive token setup
   - Automatic configuration

3. **scripts/setup-platform-token.ps1**
   - PowerShell script for Windows
   - Interactive token setup
   - Environment variable configuration

### Updated Files

1. **README_SERVICE.md**
   - Added Banking Service configuration
   - Updated payment flow description
   - Reference to integration guide

2. **application.yml**
   - Added banking-service configuration section
   - Platform payment token configuration

---

## Migration Checklist

- [x] Update BankingServiceClient with platform token support
- [x] Modify PaymentService payment verification flow
- [x] Update refund processing logic
- [x] Add configuration in application.yml
- [x] Create setup scripts for platform token
- [x] Create comprehensive documentation
- [x] Update README with new flow

## Next Steps

1. **Obtain Platform Payment Token:**
   - Run setup script or manually obtain token
   - Configure in Payment Service

2. **Test Payment Flow:**
   - Create test payment
   - Verify 3% platform fee is collected
   - Check all balances are correct

3. **Monitor Platform Fees:**
   - Review logs for platform fee transfers
   - Reconcile with Banking System balance
   - Handle any failed fee transfers

4. **Token Validation Strategy:**
   - Validate token on service startup
   - Monitor for invalid token errors
   - Document token regeneration process if needed

---

## Support

For issues or questions:
- Review `BANKING_API_INTEGRATION.md` for detailed documentation
- Check logs for transfer failures
- Verify Banking System is accessible
- Ensure platform token is configured and valid

**Related Files:**
- `API_DOCUMENTATION_BANKING.md` - Banking System API reference
- `BANKING_API_INTEGRATION.md` - Integration guide
- `README_SERVICE.md` - Payment Service documentation
