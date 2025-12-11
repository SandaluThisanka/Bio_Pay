# Merchant Registration and Login Implementation Summary

This document summarizes the implementation of merchant registration with email verification.

## What Was Implemented

### 1. Backend (Java Spring Boot)

#### Updated Files:

**MerchantService.java**
- Added email verification storage maps (`tempVerificationCodes`, `tempExpiry`, `verifiedEmails`)
- Added `EmailService` dependency
- Implemented `sendVerificationCode()` method to generate and send 6-digit verification codes
- Implemented `verifyEmail()` method to validate verification codes
- Updated `registerMerchant()` to check for email verification before registration
- Added welcome email after successful registration
- Added `generateVerificationCode()` helper method

**MerchantController.java**
- Added `/send-verification-code` POST endpoint
- Added `/verify-email` POST endpoint
- Added Swagger documentation to all endpoints
- Added `@Tag` annotation for API grouping
- Enhanced existing endpoints with proper Swagger annotations

#### Existing DTOs (Already Present):
- `SendVerificationCodeRequest.java` - for sending verification codes
- `VerifyEmailRequest.java` - for verifying email with code
- `MerchantRegistrationRequest.java` - for merchant registration
- `LoginRequest.java` - for merchant login
- `MerchantResponse.java` - merchant data response
- `LoginResponse.java` - login response with token

### 2. Frontend (Flutter)

#### New Directory Structure:
```
bio_pay_merchant/lib/
├── services/
│   ├── merchant_api_service.dart
│   └── README.md
└── models/
    ├── api_response.dart
    ├── login_request.dart
    ├── login_response.dart
    ├── merchant_registration_request.dart
    ├── merchant_response.dart
    ├── send_verification_code_request.dart
    └── verify_email_request.dart
```

#### Created Files:

**services/merchant_api_service.dart**
- `sendVerificationCode()` - Sends verification code to email
- `verifyEmail()` - Verifies email with code
- `registerMerchant()` - Registers new merchant (requires verified email)
- `loginMerchant()` - Authenticates merchant
- `getMerchant()` - Retrieves merchant details

**models/** (7 new model files)
- Request/Response DTOs matching backend structure
- Proper JSON serialization/deserialization
- Type-safe data models

**services/README.md**
- Complete usage documentation
- Code examples for all operations
- Configuration instructions
- Complete registration flow example

#### Updated Files:

**pubspec.yaml**
- Added `http: ^1.1.0` package dependency

## API Endpoints

### Merchant Registration Flow

1. **POST** `/api/merchants/send-verification-code`
   - Body: `{ "email": "merchant@example.com" }`
   - Sends 6-digit code to email
   - Code expires in 24 hours

2. **POST** `/api/merchants/verify-email`
   - Body: `{ "email": "merchant@example.com", "verificationCode": "123456" }`
   - Verifies the code
   - Marks email as verified for 24 hours

3. **POST** `/api/merchants/register`
   - Body: `{ "email", "password", "businessName", ... }`
   - Requires email to be verified
   - Creates merchant account
   - Sends welcome email

4. **POST** `/api/merchants/login`
   - Body: `{ "email", "password" }`
   - Returns JWT token and refresh token
   - Includes merchant data

5. **GET** `/api/merchants/{merchantId}`
   - Requires Bearer token
   - Returns merchant profile

## Registration Flow

```
1. User enters email
   ↓
2. Frontend calls sendVerificationCode()
   ↓
3. Backend generates code and sends email
   ↓
4. User receives email with code
   ↓
5. User enters code in app
   ↓
6. Frontend calls verifyEmail()
   ↓
7. Backend validates and marks email as verified
   ↓
8. User fills registration form
   ↓
9. Frontend calls registerMerchant()
   ↓
10. Backend checks email verification and creates account
    ↓
11. Success! Welcome email sent
```

## Security Features

- Email verification required before registration
- Verification codes expire in 24 hours
- Password encoding using BCrypt
- JWT token-based authentication
- Account lockout after 5 failed login attempts
- Duplicate email/phone/business name prevention

## Usage Instructions

### For Frontend Developers:

1. **Install dependencies:**
   ```bash
   cd bio_pay_merchant
   flutter pub get
   ```

2. **Update API base URL** in `merchant_api_service.dart`:
   ```dart
   static const String baseUrl = 'http://YOUR_IP:8080/api/merchants';
   ```

3. **Implement the flow in your UI screens** - see `services/README.md` for examples

### For Backend Developers:

1. **Make sure EmailService is configured** with SMTP settings
2. **Test endpoints** using the existing Postman collection or Swagger UI
3. **Verify email templates** are working correctly

## Testing

### Backend API Testing:

Use Postman or curl to test the flow:

```bash
# 1. Send verification code
curl -X POST http://localhost:8080/api/merchants/send-verification-code \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com"}'

# 2. Verify email (use code from email)
curl -X POST http://localhost:8080/api/merchants/verify-email \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","verificationCode":"123456"}'

# 3. Register merchant
curl -X POST http://localhost:8080/api/merchants/register \
  -H "Content-Type: application/json" \
  -d '{
    "email":"test@example.com",
    "password":"SecurePass123!",
    "businessName":"Test Shop",
    "ownerName":"John Doe",
    "phoneNumber":"+94771234567"
  }'
```

### Frontend Testing:

See the example code in `bio_pay_merchant/lib/services/README.md`

## Next Steps

1. **Integrate with UI screens:**
   - Update `registration_step1_screen.dart` to collect email and send verification
   - Update `registration_step2_screen.dart` to verify email with code
   - Update `registration_step3_screen.dart` to complete registration
   - Update `registration_success_screen.dart` navigation

2. **Add state management** (Provider, Riverpod, or Bloc) for:
   - Managing registration flow state
   - Storing authentication tokens
   - Persisting user session

3. **Add error handling UI:**
   - Show user-friendly error messages
   - Handle network errors gracefully
   - Add loading indicators

4. **Add secure token storage:**
   - Use `flutter_secure_storage` package
   - Store JWT tokens securely
   - Implement token refresh logic

## Files Changed

### Backend:
- `backend/payment-service/src/main/java/com/biopay/paymentservice/controller/MerchantController.java`
- `backend/payment-service/src/main/java/com/biopay/paymentservice/service/MerchantService.java`

### Frontend:
- `bio_pay_merchant/pubspec.yaml` (added http dependency)
- `bio_pay_merchant/lib/services/merchant_api_service.dart` (new)
- `bio_pay_merchant/lib/services/README.md` (new)
- `bio_pay_merchant/lib/models/api_response.dart` (new)
- `bio_pay_merchant/lib/models/login_request.dart` (new)
- `bio_pay_merchant/lib/models/login_response.dart` (new)
- `bio_pay_merchant/lib/models/merchant_registration_request.dart` (new)
- `bio_pay_merchant/lib/models/merchant_response.dart` (new)
- `bio_pay_merchant/lib/models/send_verification_code_request.dart` (new)
- `bio_pay_merchant/lib/models/verify_email_request.dart` (new)

## Documentation

All API endpoints are documented with Swagger/OpenAPI annotations and can be viewed at:
- `http://localhost:8080/swagger-ui/index.html` (when backend is running)
