# BioPay Payment Service - Postman Collection Guide

## 📦 Files Included

1. **BioPay_Payment_Service.postman_collection.json** - Complete API collection
2. **BioPay_Local.postman_environment.json** - Local environment variables

## 🚀 Quick Setup

### Step 1: Import to Postman

1. **Import Collection:**
   - Open Postman
   - Click **Import** button (top left)
   - Drag & drop `BioPay_Payment_Service.postman_collection.json`
   - Or click "Upload Files" and select the file

2. **Import Environment:**
   - Click **Import** again
   - Drag & drop `BioPay_Local.postman_environment.json`
   - Or click "Upload Files" and select the file

3. **Activate Environment:**
   - Select "BioPay Local Environment" from environment dropdown (top right)

### Step 2: Start the Service

```bash
cd backend/payment-service
mvn spring-boot:run
```

Verify service is running: http://localhost:8080/api/v1/health

## 📚 API Collection Structure

The collection is organized into 5 main folders:

### 1. Health Check
- **Health Check** - Verify service is running

### 2. User Management (7 endpoints)
- Register User
- Verify Email
- User Login
- Get User by ID
- Get User by Email
- Link Payment Card
- Link Face Biometric

### 3. Merchant Management (5 endpoints)
- Register Merchant
- Merchant Login
- Onboard Merchant
- Complete Onboarding
- Get Merchant

### 4. Payment Processing (6 endpoints)
- Initiate Payment
- Verify and Charge Payment
- Get Transaction by ID
- Get User Transactions
- Get Merchant Transactions
- Refund Transaction

### 5. Withdrawals (6 endpoints)
- Request Withdrawal
- Get Withdrawal by ID
- Get Merchant Withdrawals
- Get All Withdrawals (Admin)
- Approve Withdrawal (Admin)
- Cancel Withdrawal

## 🔄 Complete Testing Workflow

### User Flow

1. **Register User**
   ```
   POST /users/register
   ```
   - Creates user account
   - Sends verification email
   - Auto-saves `userId` and `userEmail` to environment

2. **Check Email**
   - Copy the 6-digit verification code from email

3. **Verify Email**
   ```
   POST /users/verify-email
   ```
   - Verifies user email
   - Sends welcome email

4. **User Login**
   ```
   POST /users/login
   ```
   - Returns JWT token
   - Auto-saves `authToken` to environment
   - Token is automatically used in subsequent requests

5. **Get User Profile**
   ```
   GET /users/{{userId}}
   ```
   - Retrieves user details

6. **Link Payment Card** (Optional)
   ```
   POST /users/{{userId}}/link-card
   ```

7. **Link Face Biometric** (Optional)
   ```
   POST /users/{{userId}}/link-face
   ```

### Merchant Flow

1. **Register Merchant**
   ```
   POST /merchants/register
   ```
   - Auto-saves `merchantId` to environment

2. **Merchant Login**
   ```
   POST /merchants/login
   ```
   - Auto-saves `merchantToken` to environment

3. **Onboard Merchant** (Stripe Connect)
   ```
   POST /merchants/{{merchantId}}/onboard
   ```

4. **Complete Onboarding**
   ```
   POST /merchants/{{merchantId}}/complete-onboarding
   ```

### Payment Flow

1. **Initiate Payment**
   ```
   POST /payments/initiate?userId={{userId}}
   ```
   - Creates pending transaction
   - Auto-saves `transactionId` to environment

2. **Verify and Charge**
   ```
   POST /payments/verify
   ```
   - Verifies biometric
   - Processes payment

3. **Get Transaction**
   ```
   GET /payments/{{transactionId}}
   ```

4. **Get User Transactions**
   ```
   GET /payments/user/{{userId}}?page=0&size=20
   ```

5. **Refund Transaction** (if needed)
   ```
   POST /payments/{{transactionId}}/refund?reason=Customer request
   ```

### Withdrawal Flow

1. **Request Withdrawal**
   ```
   POST /withdrawals/request?merchantId={{merchantId}}
   ```
   - Auto-saves `withdrawalId` to environment

2. **Get Withdrawal Details**
   ```
   GET /withdrawals/{{withdrawalId}}
   ```

3. **Get Merchant Withdrawals**
   ```
   GET /withdrawals/merchant/{{merchantId}}
   ```

4. **Approve Withdrawal** (Admin)
   ```
   POST /withdrawals/{{withdrawalId}}/approve?adminId=1
   ```

## 🔐 Authentication

Most endpoints require JWT authentication. The collection automatically:
- Saves tokens after login
- Uses tokens in subsequent requests via `{{authToken}}` or `{{merchantToken}}`

### Manual Token Setup (if needed)
1. Login to get token
2. Go to Environment variables
3. Set `authToken` or `merchantToken` value

## 🎯 Environment Variables

The following variables are automatically managed:

| Variable | Description | Auto-set |
|----------|-------------|----------|
| `baseUrl` | API base URL | ❌ |
| `authToken` | User JWT token | ✅ |
| `refreshToken` | Refresh token | ✅ |
| `merchantToken` | Merchant JWT token | ✅ |
| `userId` | Current user ID | ✅ |
| `userEmail` | User email | ✅ |
| `merchantId` | Merchant ID | ✅ |
| `merchantEmail` | Merchant email | ✅ |
| `transactionId` | Latest transaction ID | ✅ |
| `withdrawalId` | Latest withdrawal ID | ✅ |

## 📝 Example Request Bodies

### Register User
```json
{
  "email": "john.doe@example.com",
  "password": "SecurePass123!",
  "fullName": "John Doe",
  "nicNumber": "199512345678",
  "phoneNumber": "+94771234567"
}
```

### Verify Email
```json
{
  "email": "john.doe@example.com",
  "verificationCode": "123456"
}
```

### Login
```json
{
  "email": "john.doe@example.com",
  "password": "SecurePass123!"
}
```

### Initiate Payment
```json
{
  "merchantId": 1,
  "amount": 100.00,
  "currency": "LKR",
  "description": "Purchase from Super Store"
}
```

### Link Payment Card
```json
{
  "paymentMethodToken": "pm_card_visa",
  "setAsDefault": true
}
```

### Register Merchant
```json
{
  "email": "merchant@store.com",
  "password": "MerchantPass123!",
  "businessName": "Super Store",
  "businessType": "RETAIL",
  "phoneNumber": "+94771234568",
  "address": "123 Main St, Colombo"
}
```

### Request Withdrawal
```json
{
  "amount": 500.00,
  "currency": "LKR",
  "notes": "Monthly withdrawal"
}
```

## 🧪 Testing Tips

### 1. Use Test Scripts
The collection includes automatic test scripts that:
- Extract IDs from responses
- Save tokens to environment
- Log success messages

### 2. Check Console
View Postman Console (bottom left) to see:
- Request/response details
- Script execution logs
- Saved variables

### 3. Sequential Testing
Run requests in order:
1. Health Check
2. Register User → Verify Email → Login
3. Register Merchant → Login
4. Initiate Payment → Verify Payment

### 4. Use Collection Runner
Run entire folders:
1. Click "..." on folder
2. Select "Run folder"
3. Configure iterations and delays
4. View results

## 🔍 Troubleshooting

### Common Issues

#### 1. Unauthorized (401)
**Problem:** Token missing or expired

**Solution:**
- Login again to get fresh token
- Check environment has correct token
- Verify Bearer token is set in Authorization

#### 2. Not Found (404)
**Problem:** Invalid ID or endpoint

**Solution:**
- Check environment variables are set
- Verify service is running
- Check endpoint URL

#### 3. Bad Request (400)
**Problem:** Invalid request body

**Solution:**
- Check required fields
- Verify data format
- Review validation errors in response

#### 4. Email Verification Failed
**Problem:** Invalid or expired code

**Solution:**
- Check email for correct code
- Code expires in 24 hours
- Register again if expired

#### 5. Connection Refused
**Problem:** Service not running

**Solution:**
```bash
cd backend/payment-service
mvn spring-boot:run
```

## 📊 Response Formats

All responses follow this structure:

### Success Response
```json
{
  "success": true,
  "message": "Operation successful",
  "data": { ... },
  "timestamp": "2025-11-16T12:00:00"
}
```

### Error Response
```json
{
  "success": false,
  "message": "Error description",
  "error": "ERROR_CODE",
  "timestamp": "2025-11-16T12:00:00"
}
```

### Paginated Response
```json
{
  "success": true,
  "data": {
    "content": [...],
    "totalElements": 100,
    "totalPages": 5,
    "size": 20,
    "number": 0
  }
}
```

## 🎨 Customization

### Change Base URL
For production or staging:
1. Duplicate environment
2. Rename (e.g., "BioPay Production")
3. Update `baseUrl` value
```
https://api.biopay.com/api/v1
```

### Add Custom Variables
1. Go to Environment
2. Click "Add"
3. Set key/value pairs

### Modify Requests
- Edit request bodies
- Add headers
- Change query parameters
- Update pre-request scripts

## 🚀 Advanced Features

### Pre-request Scripts
Run JavaScript before request:
```javascript
pm.environment.set("timestamp", new Date().getTime());
```

### Test Scripts
Validate responses:
```javascript
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

pm.test("Response has data", function () {
    const jsonData = pm.response.json();
    pm.expect(jsonData.data).to.exist;
});
```

### Generate Code
Generate code snippets:
1. Click "</>" button
2. Select language (cURL, JavaScript, Python, etc.)
3. Copy and use in your app

## 📖 API Documentation

For detailed API documentation, visit:
- **Swagger UI:** http://localhost:8080/api/v1/swagger-ui.html
- **API Docs:** http://localhost:8080/api/v1/api-docs

## 🔄 Continuous Integration

### Export Collection
1. Click "..." on collection
2. Select "Export"
3. Save JSON file
4. Commit to version control

### Newman (CLI)
Run collection from command line:
```bash
# Install Newman
npm install -g newman

# Run collection
newman run BioPay_Payment_Service.postman_collection.json \
  -e BioPay_Local.postman_environment.json
```

## 📞 Support

If you encounter issues:
1. Check service logs
2. Verify environment variables
3. Review request/response in Postman Console
4. Contact: support@biopay.com

## 📚 Additional Resources

- [Postman Documentation](https://learning.postman.com/docs/)
- [API Testing Best Practices](https://www.postman.com/api-platform/api-testing/)
- [Spring Boot REST API Guide](https://spring.io/guides/gs/rest-service/)

---

**Happy Testing! 🎉**

Last Updated: November 16, 2025
