# 🔥 **UPDATED FULL SYSTEM FLOW PROMPT (Biometric Payment System — AI Agent Ready)**

You can paste this entire prompt into any AI agent.

---

# **AI Agent – Core System Flow Specification (Biometric Payment Platform)

(Updated: Face Enrollment Must Happen at Merchant Only | Banking System Integration)**

You are assisting in building a **biometric-based payment platform** that uses a **custom Banking System**, **face recognition**, and **two microservices**:

* **Biometric Service (FastAPI / Python)**
* **Payment Service (Spring Boot)**

There are two apps:

* **User App (Flutter)**
* **Merchant App (Flutter)**

The system enables users to register, link cards from the **Banking System**, enroll their face **exclusively at a merchant**, and pay using face recognition. Merchants register through the merchant app and link their Banking System cards to receive payouts. The platform takes a **3% fee** per transaction, which is collected in a dedicated platform account in the Banking System.

Your task is to reason about, generate code, architecture, validations, and system logic fully aligned with the following flow.

---

# 🌐 **1. Microservices Overview**

## **A. Biometric Service (FastAPI)**

Responsibilities:

* Face enrollment
* Face verification
* Face → User linking
* Embedding extraction
* Secure embedding storage
* Matching threshold logic

APIs:

* `POST /biometric/enroll`
* `POST /biometric/verify`
* `POST /biometric/link-face`
* `GET /biometric/user/{id}`

DB: MongoDB
Collections:

* `faces` (customer face embeddings)
* `merchant_faces` (optional: verification temporary storage)

---

## **B. Payment Service (Spring Boot)**

Responsibilities:

* User management
* Merchant onboarding
* Card verification and payment token management via Banking System
* Money transfers via Banking System API
* Platform fee logic (3%)
* Merchant balances
* Withdrawal endpoints
* Integration with Banking System for all financial operations

APIs:

* `/users/register`
* `/users/link-card` (verifies card with Banking System, stores payment token)
* `/users/link-face`
* `/merchants/register`
* `/merchants/link-card` (verifies card with Banking System, stores payment token)
* `/payment/initiate`
* `/payment/verify` (processes payment via Banking System)
* `/merchants/withdraw`
* `/merchants/balance`
* `/platform/balance` (platform fee collection account)

DB: PostgreSQL
Tables:

* `users`
* `merchants`
* `transactions`
* `withdrawals`

---

# 👤 **2. User App Flow (Updated)**

## **Registration**

1. User registers using User App
2. Payment Service creates:

   * User record in PostgreSQL
   * Returns `userId`

## **Card Linking**

3. User enters their Banking System card details (16-digit card number, CVV, expiry)
4. User App sends card details to Payment Service
5. Payment Service calls Banking System API:
   ```
   POST /api/external/verify-card
   { cardNumber, cvv, expiry }
   ```
6. Banking System verifies card and returns `paymentToken` (UUID)
7. Payment Service stores:
   * `paymentToken` (for transactions)
   * Last 4 digits of card (for display)
8. Card linking complete

---

# 🔄 **3. UPDATED FACE ENROLLMENT FLOW (Customer cannot self-scan)**

## **Step 1 — User Initiates Enrollment**

1. In User App → user taps “Enroll Face”
2. App displays message:
   **“Go to any partner merchant to complete face registration.”**

User App CANNOT capture face.

---

## **Step 2 — Merchant Captures Face**

3. Customer goes to merchant shop
4. Merchant opens Merchant App → selects “Enroll Customer Face”
5. Merchant App captures customer’s face
6. Merchant App calls Biometric Service:

```
POST /biometric/enroll
{ image: <captured face> }
```

7. Biometric Service:

   * Extracts embedding
   * Stores embedding
   * Returns `faceId`

---

## **Step 3 — Merchant App Generates QR Code**

8. Merchant App generates a **one-time QR code** containing:

```
{
  "faceId": "...",
  "merchantId": "...",
  "sessionToken": "... (temporary)"
}
```

---

## **Step 4 — User App Scans QR Code**

9. User scans QR using User App
10. User App sends request:

```
POST /users/link-face
{
  "userId": "...",
  "faceId": "...",
  "merchantId": "...",
  "sessionToken": "..."
}
```

11. Payment Service verifies session token
12. Payment Service calls Biometric Service:

```
POST /biometric/link-face
{
  "userId": "...",
  "faceId": "..."
}
```

13. Biometric Service links face → user
14. User is now biometric-enabled

---

# 🏪 **4. Merchant App Flow**

## **Merchant Registration**

1. Merchant signs up in Merchant App
2. Payment Service creates merchant record in PostgreSQL
3. Merchant links their Banking System card:
   * Merchant enters card details (16-digit card number, CVV, expiry)
   * Merchant App sends to Payment Service
   * Payment Service calls Banking System API to verify and get payment token
   * Payment Service stores merchant's payment token
4. Merchant is ready to receive payments

---

# 💳 **5. Payment Flow Using Banking System (Face → User → Transfer)**

1. Customer arrives at merchant shop
2. Merchant opens “Verify Customer”
3. Merchant App scans customer’s face
4. Merchant App sends image → Biometric Service:

```
POST /biometric/verify
```

5. Biometric Service returns:

```
{ "match": true, "userId": "..." }
```

6. Merchant enters amount (in LKR)
7. Merchant App sends:

```
POST /payment/initiate
{
  "userId": "...",
  "merchantId": "...",
  "amount": ...
}
```

8. Payment Service creates pending transaction
9. Merchant App captures customer's face again for verification
10. Merchant App sends:

```
POST /payment/verify
{
  "transactionId": "...",
  "faceData": "..."
}
```

---

## **Banking System Transfer Logic**

11. Payment Service:
   * Verifies face with Biometric Service
   * Fetches user's payment token
   * Fetches merchant's payment token
   * Fetches platform's payment token (for 3% fee)

12. Payment Service calls Banking System API:

```
POST /api/external/transfer
{
  "senderToken": userPaymentToken,
  "receiverToken": merchantPaymentToken,
  "amount": X * 0.97 (LKR)
}
```

13. Payment Service calls Banking System API again for platform fee:

```
POST /api/external/transfer
{
  "senderToken": userPaymentToken,
  "receiverToken": platformPaymentToken,
  "amount": X * 0.03 (LKR)
}
```

## Result:

✔ Banking System transfers money from customer to merchant (**97%**)
✔ Banking System transfers platform fee (**3%**) to platform account
✔ All amounts in **LKR (Sri Lankan Rupees)**

14. Payment Service stores transaction record
15. Updates merchant balance locally

---

# 💸 **6. Merchant Payout Flow**

Merchants can withdraw their earnings to their bank account:

* `/merchants/balance` - View current balance in LKR
* `/merchants/withdraw` - Request withdrawal (integrates with Banking System withdrawal API)

Platform owner can withdraw platform fees:

* `/platform/balance` - View total platform fees collected in dedicated platform account
* `/platform/withdraw` - Transfer platform fees to owner's bank account

---

# 🔐 **7. Security Rules**

* Only merchants may capture face images
* User app never handles face images
* Face embeddings never leave biometric service
* PaymentService never sees raw images
* Banking System API URL must come from environment variables
* Card numbers are encrypted in Banking System database (AES-256)
* Payment Service only stores payment tokens, never raw card details
* All payments must be server-side only via Banking System APIs
* QR codes used for face linking must be one-time and expire
* All transactions are in LKR (Sri Lankan Rupees)

---

# 🔧 **8. AI Agent Responsibilities**

The agent must be able to:

* Generate backend code (Spring Boot, FastAPI, MERN for Banking System)
* Produce Flutter UI flows
* Create API documentation
* Write SQL & NoSQL schemas
* Produce sequence/architecture diagrams
* Validate the entire flow
* Identify logical issues and improve design
* Maintain consistency with:

  * 3% platform fee
  * Banking System integration (MERN stack)
  * Payment token-based transactions
  * Merchant-only face enrollment
  * Two-microservice architecture (Payment + Biometric + Banking System)
  * LKR currency for all transactions

---

# 🧠 **9. Key Rules for the Agent**

* Never allow customer app to scan/upload face
* Every face must be merchant-scanned
* Payments must always:

  * Use Banking System API for transfers
  * Split payment: 97% to merchant, 3% to platform
  * Be processed via payment tokens (never raw card details)
  * Be denominated in LKR
* Never bypass Banking System for financial operations
* Never store raw card numbers in Payment Service (only payment tokens)
* Card numbers must be encrypted in Banking System database (AES-256)
* Biometric data is never shared between services
* Banking System must be a separate MERN stack application

---

# ✅ **This is the updated, fully corrected, ready-to-use system prompt.**

If you want, I can also generate:

✅ UML diagrams
✅ API specification document
✅ Database schema diagrams
✅ A short engineer-friendly version

Just tell me what you need.

