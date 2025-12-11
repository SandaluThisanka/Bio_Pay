# BioPay Payment System - Setup & Verification Checklist

## Pre-requisites Checklist

- [ ] **Banking System Running**
  - URL: `http://localhost:5000`
  - MongoDB connected
  - Admin account exists (admin/admin123)
  - BioPay platform account exists (biopay_platform/biopay123)

- [ ] **Payment Service Dependencies**
  - Java 21+ installed
  - Maven 3.8+ installed
  - PostgreSQL 15+ installed and running
  - Database `biopay_payment` created

- [ ] **Biometric Service Running**
  - URL: `http://localhost:8001`
  - AWS Rekognition configured
  - Face enrollment working

---

## Setup Checklist

### 1. Database Setup

- [ ] Create PostgreSQL database
  ```sql
  CREATE DATABASE biopay_payment;
  ```

- [ ] Verify connection in `application.yml`
  ```yaml
  spring:
    datasource:
      url: jdbc:postgresql://localhost:5432/biopay_payment
      username: postgres
      password: postgres
  ```

### 2. Banking Service Configuration

- [ ] Verify Banking System is accessible
  ```bash
  curl http://localhost:5000/api/health
  ```

- [ ] Login as admin to Banking System
  ```bash
  POST http://localhost:5000/api/auth/login
  {
    "username": "admin",
    "password": "admin123"
  }
  ```
  Save the JWT token: `_________________`

### 3. BioPay Platform Token Setup

**Option A: Using PowerShell Script (Recommended for Windows)**

- [ ] Navigate to scripts folder
  ```powershell
  cd backend/payment-service/scripts
  ```

- [ ] Run setup script
  ```powershell
  .\setup-platform-token.ps1
  ```

- [ ] Follow the interactive prompts
- [ ] Copy the generated token

**Option B: Manual Setup**

- [ ] Get BioPay platform user ID
  ```bash
  GET http://localhost:5000/api/admin/users
  Authorization: Bearer <admin_token>
  ```
  BioPay Platform User ID: `_________________`

- [ ] Get platform card details
  ```bash
  GET http://localhost:5000/api/admin/users/<platform_user_id>
  Authorization: Bearer <admin_token>
  ```
  Card Number: `_________________`
  CVV: `_________________`
  Expiry: `_________________`

- [ ] Verify card and get payment token
  ```bash
  POST http://localhost:5000/api/external/verify-card
  {
    "cardNumber": "________________",
    "cvv": "___",
    "expiry": "MM/YY"
  }
  ```
  Payment Token: `_________________`

### 4. Configure Payment Service

**Choose One:**

- [ ] **Option A: Environment Variable**
  ```powershell
  # PowerShell
  $env:BIOPAY_PLATFORM_TOKEN = "your-token-here"
  
  # Bash
  export BIOPAY_PLATFORM_TOKEN="your-token-here"
  ```

- [ ] **Option B: Update application.yml**
  ```yaml
  app:
    banking-service:
      platform-payment-token: "your-token-here"
  ```

### 5. Build and Run Payment Service

- [ ] Build the project
  ```bash
  mvn clean install
  ```

- [ ] Run the service
  ```bash
  mvn spring-boot:run
  ```

- [ ] Verify service is running
  ```bash
  GET http://localhost:8080/api/v1/health
  ```

---

## Testing Checklist

### Test 1: User Registration and Card Linking

- [ ] **Register Test User**
  ```bash
  POST http://localhost:8080/api/v1/users/send-verification-code
  {
    "email": "testuser@example.com"
  }
  ```

- [ ] **Verify Email**
  ```bash
  POST http://localhost:8080/api/v1/users/verify-email
  {
    "email": "testuser@example.com",
    "code": "verification-code-from-email"
  }
  ```

- [ ] **Complete Registration**
  ```bash
  POST http://localhost:8080/api/v1/users/register
  {
    "email": "testuser@example.com",
    "password": "Test123!@#",
    "fullName": "Test User",
    "phoneNumber": "0771234567",
    "nicNumber": "123456789V",
    "dateOfBirth": "1990-01-01"
  }
  ```
  User ID: `_________________`

- [ ] **Login User**
  ```bash
  POST http://localhost:8080/api/v1/users/login
  {
    "nicNumber": "123456789V",
    "password": "Test123!@#"
  }
  ```
  JWT Token: `_________________`

- [ ] **Link User Card**
  
  First, create user in Banking System with initial balance:
  ```bash
  POST http://localhost:5000/api/admin/users
  Authorization: Bearer <admin_token>
  {
    "username": "test_user_card",
    "initialBalance": 50000
  }
  ```
  Note tempPassword and card details
  
  Then link card in Payment Service:
  ```bash
  POST http://localhost:8080/api/v1/users/{userId}/link-card
  {
    "cardNumber": "card-from-banking-system",
    "cvv": "cvv-from-banking-system",
    "expiry": "expiry-from-banking-system"
  }
  ```

### Test 2: Merchant Registration and Card Linking

- [ ] **Register Test Merchant**
  ```bash
  POST http://localhost:8080/api/v1/merchants/register
  {
    "email": "testmerchant@example.com",
    "password": "Merchant123!@#",
    "businessName": "Test Store",
    "ownerName": "Store Owner",
    "phoneNumber": "0777654321",
    "businessAddress": "123 Test St",
    "businessType": "RETAIL"
  }
  ```
  Merchant ID: `_________________`

- [ ] **Login Merchant**
  ```bash
  POST http://localhost:8080/api/v1/merchants/login
  {
    "email": "testmerchant@example.com",
    "password": "Merchant123!@#"
  }
  ```

- [ ] **Link Merchant Card**
  
  Create merchant card in Banking System:
  ```bash
  POST http://localhost:5000/api/admin/users
  Authorization: Bearer <admin_token>
  {
    "username": "test_merchant_card",
    "initialBalance": 0
  }
  ```
  
  Link card:
  ```bash
  POST http://localhost:8080/api/v1/merchants/{merchantId}/link-card
  {
    "cardNumber": "merchant-card-number",
    "cvv": "merchant-cvv",
    "expiry": "merchant-expiry"
  }
  ```

### Test 3: Face Enrollment

- [ ] **Enroll User Face**
  ```bash
  POST http://localhost:8080/api/v1/users/{userId}/link-face
  {
    "faceData": "base64-encoded-face-image"
  }
  ```

### Test 4: End-to-End Payment

- [ ] **Check Initial Balances**
  
  User balance in Banking System:
  ```bash
  GET http://localhost:5000/api/admin/users/{user_id}
  Authorization: Bearer <admin_token>
  ```
  Initial User Balance: `_________________`
  
  Merchant balance:
  ```bash
  GET http://localhost:8080/api/v1/merchants/{merchantId}/balance
  ```
  Initial Merchant Balance: `_________________`
  
  Platform balance in Banking System:
  ```bash
  GET http://localhost:5000/api/admin/users/{platform_user_id}
  Authorization: Bearer <admin_token>
  ```
  Initial Platform Balance: `_________________`

- [ ] **Initiate Payment**
  ```bash
  POST http://localhost:8080/api/v1/payments/initiate?userId={userId}
  {
    "merchantId": {merchantId},
    "amount": 10000,
    "currency": "LKR",
    "description": "Test payment"
  }
  ```
  Transaction ID: `_________________`
  Session ID: `_________________`

- [ ] **Verify and Complete Payment**
  ```bash
  POST http://localhost:8080/api/v1/payments/verify
  {
    "transactionId": "transaction-id-from-above",
    "faceData": "base64-encoded-face-image"
  }
  ```
  Expected Response Status: `COMPLETED`

- [ ] **Verify Final Balances**
  
  User balance (should be -10,000):
  ```bash
  GET http://localhost:5000/api/admin/users/{user_id}
  Authorization: Bearer <admin_token>
  ```
  Final User Balance: `_________________`
  Expected: Initial - 10,000 = `_________________`
  
  Merchant balance in Banking System (should be +9,700):
  ```bash
  GET http://localhost:5000/api/admin/users/{merchant_banking_user_id}
  Authorization: Bearer <admin_token>
  ```
  Merchant Card Balance: `_________________`
  Expected: Initial + 9,700 = `_________________`
  
  Merchant balance in Payment Service:
  ```bash
  GET http://localhost:8080/api/v1/merchants/{merchantId}/balance
  ```
  Merchant Available Balance: `_________________`
  Expected: +9,700 LKR
  
  Platform balance (should be +300):
  ```bash
  GET http://localhost:5000/api/admin/users/{platform_user_id}
  Authorization: Bearer <admin_token>
  ```
  Final Platform Balance: `_________________`
  Expected: Initial + 300 = `_________________`

### Test 5: Verify Logs

- [ ] **Check Payment Service Logs**
  
  Look for these log messages:
  ```
  ✓ "Payment initiated with transaction ID: ..."
  ✓ "Transfer successful: 10000 LKR from ... to ..."
  ✓ "Transfer successful: 300 LKR from ... to ..."
  ✓ "Payment completed successfully: ... (Amount: 10000 LKR, Merchant Net: 9700 LKR, Platform Fee: 300 LKR)"
  ```

- [ ] **Check for any warnings or errors**
  ```
  ⚠ Platform fee transfer failed
  ⚠ BioPay platform payment token not configured
  ❌ Payment transfer from user to merchant failed
  ```

### Test 6: Refund Testing

- [ ] **Process Refund**
  ```bash
  POST http://localhost:8080/api/v1/payments/{transactionId}/refund
  {
    "reason": "Test refund"
  }
  ```
  
- [ ] **Verify Refund Balances**
  - User should receive 10,000 LKR back
  - Merchant should lose 9,700 LKR
  - Platform should return 300 LKR to merchant first

---

## Troubleshooting Checklist

### Issue: Platform Token Not Working

- [ ] Verify token is configured correctly
  ```bash
  # Check environment variable
  echo $BIOPAY_PLATFORM_TOKEN
  # or
  echo $env:BIOPAY_PLATFORM_TOKEN
  ```

- [ ] Verify token is valid in Banking System
  - Tokens are permanent but can be manually deleted
  - Re-run setup script to get new token if needed

- [ ] Verify platform card details in Banking System

### Issue: Payment Transfer Fails

- [ ] Verify Banking System is running
  ```bash
  curl http://localhost:5000/api/health
  ```

- [ ] Check user has sufficient balance in Banking System

- [ ] Verify payment tokens are valid (not expired)

- [ ] Check logs for detailed error messages

### Issue: Biometric Verification Fails

- [ ] Verify Biometric Service is running
  ```bash
  curl http://localhost:8001/health
  ```

- [ ] Verify user has enrolled face

- [ ] Check face image quality and format

### Issue: Database Connection Fails

- [ ] Verify PostgreSQL is running
  ```bash
  # Windows
  Get-Service postgresql*
  
  # Linux
  systemctl status postgresql
  ```

- [ ] Check database credentials in application.yml

- [ ] Verify database exists
  ```sql
  \l biopay_payment
  ```

---

## Production Readiness Checklist

- [ ] **Security**
  - [ ] Change JWT secret key
  - [ ] Use strong database password
  - [ ] Enable HTTPS
  - [ ] Implement rate limiting
  - [ ] Add API authentication

- [ ] **Token Management**
  - [ ] Validate platform token on service startup
  - [ ] Set up token validation monitoring
  - [ ] Document token regeneration procedure (if needed)

- [ ] **Monitoring**
  - [ ] Set up logging aggregation
  - [ ] Configure alerts for failed platform fee transfers
  - [ ] Monitor transaction success rates
  - [ ] Track platform balance reconciliation

- [ ] **Backup**
  - [ ] Set up database backups
  - [ ] Document recovery procedures
  - [ ] Store platform card details securely

- [ ] **Documentation**
  - [ ] Update API documentation
  - [ ] Create runbooks for common issues
  - [ ] Document token refresh procedure

---

## Success Criteria

✓ **All services running**
  - Banking System (port 5000)
  - Payment Service (port 8080)
  - Biometric Service (port 8001)
  - PostgreSQL (port 5432)

✓ **Platform token configured**
  - Token obtained from Banking System
  - Configured in Payment Service
  - Not expired

✓ **Test payment successful**
  - User balance decreased by full amount
  - Merchant received 97% in Banking System
  - Platform received 3% in Banking System
  - Merchant balance shows 97% in Payment Service
  - Transaction status: COMPLETED

✓ **Logs showing correct flow**
  - Payment initiation logged
  - Both transfers logged as successful
  - Platform fee amount logged correctly
  - No errors or warnings

---

## Quick Reference

### Service URLs
- Banking System: `http://localhost:5000`
- Payment Service: `http://localhost:8080`
- Biometric Service: `http://localhost:8001`

### Test Accounts
- Banking Admin: `admin` / `admin123`
- BioPay Platform: `biopay_platform` / `biopay123`

### Key Files
- Configuration: `src/main/resources/application.yml`
- Banking Client: `BankingServiceClient.java`
- Payment Logic: `PaymentService.java`
- Setup Script: `scripts/setup-platform-token.ps1`

### Documentation
- `BANKING_API_INTEGRATION.md` - Integration guide
- `PAYMENT_FLOW_DIAGRAM.md` - Visual flow diagrams
- `PAYMENT_SYSTEM_UPDATE_SUMMARY.md` - Update summary
- `API_DOCUMENTATION_BANKING.md` - Banking API reference

---

**Last Updated:** November 21, 2025  
**Version:** 1.0.0
