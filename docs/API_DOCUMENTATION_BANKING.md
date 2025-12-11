# Banking System API Documentation

This document provides comprehensive API endpoint documentation for the NextGen Banking System. All endpoints use JSON for request and response bodies.

## Base URL
```
http://localhost:5000/api
```

---

## Authentication Endpoints

### 1. Login User
**Endpoint:** `POST /auth/login`  
**Access:** Public  
**Description:** Authenticate a user and receive a JWT token.

**Request Body:**
```json
{
  "username": "admin",
  "password": "admin123"
}
```

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "username": "admin",
  "role": "admin",
  "isFirstLogin": false,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Error Response (401):**
```json
{
  "message": "Invalid username or password"
}
```

**Usage Notes:**
- Store the `token` in localStorage or sessionStorage
- Include token in Authorization header for protected routes: `Bearer <token>`
- Check `isFirstLogin` - if true, redirect to change password page
- Check `role` for admin/user routing

---

### 2. Change Password
**Endpoint:** `POST /auth/change-password`  
**Access:** Private (requires JWT token)  
**Description:** Change user's password and set isFirstLogin to false.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Request Body:**
```json
{
  "oldPassword": "user123",
  "newPassword": "newSecurePassword123"
}
```

**Success Response (200):**
```json
{
  "message": "Password updated successfully"
}
```

**Error Response (400):**
```json
{
  "message": "Invalid old password"
}
```

**Usage Notes:**
- Required on first login (when isFirstLogin is true)
- Old password must match current password
- After success, user is no longer in first login state

---

## User Management Endpoints (Admin Only)

### 3. Create New User
**Endpoint:** `POST /admin/users`  
**Access:** Private/Admin  
**Description:** Register a new user account with virtual card.

**Headers:**
```
Authorization: Bearer <admin_jwt_token>
```

**Request Body:**
```json
{
  "username": "jane_smith",
  "initialBalance": 25000
}
```

**Success Response (201):**
```json
{
  "_id": "507f1f77bcf86cd799439012",
  "username": "jane_smith",
  "tempPassword": "a7b3x9k2",
  "card": {
    "cardNumber": "4532123456789012",
    "balance": 25000
  }
}
```

**Error Response (400):**
```json
{
  "message": "User already exists"
}
```

**Usage Notes:**
- Admin must provide tempPassword to new user
- Card is automatically created with 16-digit number, CVV, and expiry
- User must change password on first login
- initialBalance can be 0 or any positive number

---

### 4. Get All Users
**Endpoint:** `GET /admin/users`  
**Access:** Private/Admin  
**Description:** Retrieve list of all users (excludes admins).

**Headers:**
```
Authorization: Bearer <admin_jwt_token>
```

**Success Response (200):**
```json
[
  {
    "_id": "507f1f77bcf86cd799439012",
    "username": "john_doe",
    "role": "user",
    "isFirstLogin": true,
    "createdAt": "2025-11-20T10:30:00.000Z",
    "updatedAt": "2025-11-20T10:30:00.000Z"
  },
  {
    "_id": "507f1f77bcf86cd799439013",
    "username": "jane_smith",
    "role": "user",
    "isFirstLogin": false,
    "createdAt": "2025-11-21T08:15:00.000Z",
    "updatedAt": "2025-11-21T09:20:00.000Z"
  }
]
```

**Usage Notes:**
- Returns only users with role "user" (not admins)
- passwordHash is excluded from response
- Use isFirstLogin to identify accounts pending setup

---

### 5. Get User Details
**Endpoint:** `GET /admin/users/:id`  
**Access:** Private/Admin  
**Description:** Get detailed information for a specific user including card balance.

**Headers:**
```
Authorization: Bearer <admin_jwt_token>
```

**URL Parameters:**
- `id` - MongoDB ObjectId of the user

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439012",
  "username": "john_doe",
  "role": "user",
  "isFirstLogin": false,
  "card": {
    "balance": 50000,
    "expiry": "12/28"
  }
}
```

**Error Response (404):**
```json
{
  "message": "User not found"
}
```
or
```json
{
  "message": "Card not found"
}
```

**Usage Notes:**
- Replace `:id` with actual user ObjectId
- Card number and CVV are not included for security
- Use this before topup to show current balance

---

### 6. Topup User Account
**Endpoint:** `POST /admin/users/:id/topup`  
**Access:** Private/Admin  
**Description:** Add funds to a user's card balance.

**Headers:**
```
Authorization: Bearer <admin_jwt_token>
```

**URL Parameters:**
- `id` - MongoDB ObjectId of the user

**Request Body:**
```json
{
  "amount": 10000
}
```

**Success Response (200):**
```json
{
  "message": "Topup successful",
  "newBalance": 60000
}
```

**Error Response (400):**
```json
{
  "message": "Invalid amount"
}
```

**Error Response (404):**
```json
{
  "message": "User not found"
}
```

**Usage Notes:**
- Amount must be greater than 0
- Creates a transaction record with type "credit"
- Transaction description includes admin username
- Returns updated balance after topup

---

## Card Endpoints

### 7. Get My Card Details
**Endpoint:** `GET /cards/me`  
**Access:** Private  
**Description:** Get logged-in user's virtual card details.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439015",
  "cardNumber": "4532123456789012",
  "cvv": "123",
  "expiry": "12/28",
  "balance": 50000
}
```

**Error Response (404):**
```json
{
  "message": "Card not found"
}
```

**Usage Notes:**
- Card number and CVV are decrypted for display
- Balance is in LKR (Sri Lankan Rupees)
- This is the only endpoint that returns full card details to the owner

---

## Transaction Endpoints

### 8. Get My Transactions
**Endpoint:** `GET /transactions/me`  
**Access:** Private  
**Description:** Get logged-in user's transaction history.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Success Response (200):**
```json
[
  {
    "_id": "507f1f77bcf86cd799439020",
    "date": "2025-11-21T14:30:00.000Z",
    "description": "Admin topup by admin",
    "amount": 10000,
    "type": "credit"
  },
  {
    "_id": "507f1f77bcf86cd799439021",
    "date": "2025-11-21T13:15:00.000Z",
    "description": "Transfer to 507f1f77bcf86cd799439016",
    "amount": -5000,
    "type": "transfer"
  }
]
```

**Usage Notes:**
- Transactions sorted by timestamp (newest first)
- Amount is negative for debits (money out), positive for credits (money in)
- Shows transactions where user is sender or receiver
- Type can be: "credit", "debit", or "transfer"

---

### 9. Get All Transactions (Admin)
**Endpoint:** `GET /transactions/all`  
**Access:** Private/Admin  
**Description:** Get all system transactions with user details.

**Headers:**
```
Authorization: Bearer <admin_jwt_token>
```

**Success Response (200):**
```json
[
  {
    "_id": "507f1f77bcf86cd799439020",
    "fromCardId": null,
    "toCardId": {
      "_id": "507f1f77bcf86cd799439015",
      "userId": "507f1f77bcf86cd799439012"
    },
    "amount": 10000,
    "type": "credit",
    "description": "Admin topup by admin",
    "timestamp": "2025-11-21T14:30:00.000Z"
  },
  {
    "_id": "507f1f77bcf86cd799439021",
    "fromCardId": {
      "_id": "507f1f77bcf86cd799439015",
      "userId": "507f1f77bcf86cd799439012"
    },
    "toCardId": {
      "_id": "507f1f77bcf86cd799439016",
      "userId": "507f1f77bcf86cd799439013"
    },
    "amount": 5000,
    "type": "transfer",
    "description": "Transfer to 507f1f77bcf86cd799439016",
    "timestamp": "2025-11-21T13:15:00.000Z"
  }
]
```

**Usage Notes:**
- Limited to 50 most recent transactions
- fromCardId is null for credit transactions (topups, deposits)
- Cards are populated with userId for tracking
- Sorted by timestamp (newest first)

---

### 10. Get Transaction Statistics (Admin)
**Endpoint:** `GET /transactions/stats`  
**Access:** Private/Admin  
**Description:** Get transaction statistics for last 30 days and overall totals.

**Headers:**
```
Authorization: Bearer <admin_jwt_token>
```

**Success Response (200):**
```json
{
  "dailyStats": [
    {
      "_id": "2025-11-01",
      "totalAmount": 45000,
      "count": 3
    },
    {
      "_id": "2025-11-02",
      "totalAmount": 82000,
      "count": 7
    }
  ],
  "totalTransactions": 156,
  "totalVolume": 2450000
}
```

**Usage Notes:**
- dailyStats covers last 30 days, grouped by date
- totalTransactions is count of all transactions in system
- totalVolume includes all transaction amounts PLUS all card balances (accounts for initial deposits)
- Useful for dashboard charts and analytics

---

## External API Endpoints

### 11. Verify Card and Generate Payment Token
**Endpoint:** `POST /external/verify-card`  
**Access:** Public  
**Description:** Verify card credentials and generate a permanent payment token.

**Request Body:**
```json
{
  "cardNumber": "4532123456789012",
  "cvv": "123",
  "expiry": "12/28"
}
```

**Success Response (200):**
```json
{
  "paymentToken": "550e8400-e29b-41d4-a716-446655440000"
}
```

**Error Response (404):**
```json
{
  "message": "Invalid Card Details"
}
```

**Error Response (400):**
```json
{
  "message": "Invalid Card Details"
}
```

**Usage Notes:**
- Simulates external merchant verification
- Token does not expire (permanent until manually deleted)
- All card details must match exactly
- Token is a UUID v4 string
- Use this token for transfer operations

---

### 12. Transfer Funds Between Tokens
**Endpoint:** `POST /external/transfer`  
**Access:** Public  
**Description:** Transfer funds between two payment tokens.

**Request Body:**
```json
{
  "senderToken": "550e8400-e29b-41d4-a716-446655440000",
  "receiverToken": "550e8400-e29b-41d4-a716-446655440001",
  "amount": 5000
}
```

**Success Response (200):**
```json
{
  "message": "Transfer Successful",
  "transactionId": "660e8400-e29b-41d4-a716-446655440002"
}
```

**Error Response (400):**
```json
{
  "message": "Invalid Sender Token"
}
```
or
```json
{
  "message": "Invalid Receiver Token"
}
```
or
```json
{
  "message": "Insufficient Funds"
}
```

**Usage Notes:**
- Both tokens must be valid
- Sender must have sufficient balance
- Creates transaction record with type "transfer"
- Automatically updates both card balances
- Returns new transaction ID for reference

---

## Authentication Middleware

All protected endpoints require JWT authentication:

**Header Format:**
```
Authorization: Bearer <jwt_token>
```

**Admin-only endpoints** also check user role:
- User role must be "admin"
- Returns 403 if non-admin tries to access

---

## Error Response Format

All errors follow this structure:
```json
{
  "message": "Error description here"
}
```

**Common HTTP Status Codes:**
- `200` - Success
- `201` - Created (new resource)
- `400` - Bad Request (invalid data)
- `401` - Unauthorized (invalid/missing token)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found (resource doesn't exist)
- `500` - Server Error

---

## Data Models

### User Object
```json
{
  "_id": "ObjectId",
  "username": "string (unique)",
  "role": "admin | user",
  "isFirstLogin": "boolean",
  "createdAt": "Date",
  "updatedAt": "Date"
}
```

### Card Object
```json
{
  "_id": "ObjectId",
  "userId": "ObjectId (ref: User)",
  "encryptedCardNumber": "string (AES-256)",
  "cvv": "string (encrypted)",
  "expiry": "string (MM/YY)",
  "balance": "number (LKR)",
  "createdAt": "Date",
  "updatedAt": "Date"
}
```

### Transaction Object
```json
{
  "_id": "ObjectId",
  "fromCardId": "ObjectId (ref: Card) | null",
  "toCardId": "ObjectId (ref: Card)",
  "amount": "number (LKR)",
  "type": "credit | debit | transfer",
  "description": "string",
  "timestamp": "Date (default: now)"
}
```

### Payment Token Object
```json
{
  "_id": "ObjectId",
  "token": "string (UUID, unique, indexed)",
  "cardId": "ObjectId (ref: Card)",
  "createdAt": "Date",
  "expiresAt": "Date"
}
```

---

## Example Workflows

### Workflow 1: Admin Creates User and Topups Account
```
1. POST /auth/login
   Body: { "username": "admin", "password": "admin123" }
   → Save token

2. POST /admin/users
   Headers: { "Authorization": "Bearer <token>" }
   Body: { "username": "new_user", "initialBalance": 10000 }
   → Note tempPassword from response

3. GET /admin/users/:id
   Headers: { "Authorization": "Bearer <token>" }
   → Verify user created with correct balance

4. POST /admin/users/:id/topup
   Headers: { "Authorization": "Bearer <token>" }
   Body: { "amount": 5000 }
   → Balance increased to 15000
```

### Workflow 2: User First Login and Password Change
```
1. POST /auth/login
   Body: { "username": "new_user", "password": "<tempPassword>" }
   → Response shows isFirstLogin: true

2. POST /auth/change-password
   Headers: { "Authorization": "Bearer <token>" }
   Body: { "oldPassword": "<tempPassword>", "newPassword": "securePass123" }
   → Password updated, isFirstLogin set to false

3. POST /auth/login
   Body: { "username": "new_user", "password": "securePass123" }
   → Can now login with new password
```

### Workflow 3: User Views Card and Transactions
```
1. POST /auth/login
   Body: { "username": "john_doe", "password": "user123" }
   → Save token

2. GET /cards/me
   Headers: { "Authorization": "Bearer <token>" }
   → Get card number, CVV, expiry, balance

3. GET /transactions/me
   Headers: { "Authorization": "Bearer <token>" }
   → Get transaction history
```

### Workflow 4: External Payment Flow
```
1. POST /external/verify-card
   Body: {
     "cardNumber": "4532123456789012",
     "cvv": "123",
     "expiry": "12/28"
   }
   → Get senderToken

2. POST /external/verify-card
   Body: {
     "cardNumber": "4532987654321098",
     "cvv": "456",
     "expiry": "06/27"
   }
   → Get receiverToken

3. POST /external/transfer
   Body: {
     "senderToken": "<senderToken>",
     "receiverToken": "<receiverToken>",
     "amount": 5000
   }
   → Transfer completed, transaction ID returned
```

---

## Testing Credentials

**Admin Account:**
- Username: `admin`
- Password: `admin123`
- Role: admin
- First Login: false

**BioPay Platform Account:**
- Username: `biopay_platform`
- Password: `biopay123`
- Role: user
- Balance: 1,000,000 LKR

**Test User Account:**
- Username: `john_doe`
- Password: `user123`
- Role: user
- First Login: true (must change password)
- Balance: 50,000 LKR

---

## Security Notes

1. **JWT Tokens:** 
   - Valid for 30 days
   - Include user ID in payload
   - Must be included in Authorization header for protected routes

2. **Password Security:**
   - Hashed using bcrypt with salt rounds of 10
   - Never returned in API responses

3. **Card Encryption:**
   - Card numbers encrypted with AES-256
   - CVV encrypted with AES-256
   - Decrypted only when owner requests own card details

4. **Payment Tokens:**
   - Do not expire (permanent until manually deleted)
   - Reusable for multiple transactions
   - UUID v4 format for unpredictability

5. **Role-Based Access:**
   - Admin endpoints check user role
   - Users can only access their own data
   - Admins can access all user data

---

## Rate Limiting & Performance

- No rate limiting implemented (demo system)
- Card verification endpoint searches all cards (not scalable - acceptable for demo)
- Transaction queries limited to 50 results for admin view
- Statistics aggregation covers 30 days only

---

## Currency

All monetary amounts are in **LKR (Sri Lankan Rupees)**

Formatting example:
- 50000 → LKR 50,000.00
- Use `toLocaleString('en-LK')` for proper formatting

---

## Support & Contact

For issues or questions about this API:
- Check MongoDB connection: `MongoDB Connected: localhost`
- Verify server running on: `http://localhost:5000`
- Frontend running on: `http://localhost:5173`

---

**Last Updated:** November 21, 2025  
**Version:** 1.0.0  
**API Type:** REST  
**Data Format:** JSON
