# Updated Development Plan – Biometric-Based Payment System (Two-Microservice Architecture with Stripe Connect)

This updated plan includes the new feature: **Merchant money receiving using Stripe Connect (Express)**. The entire system now supports user face-based payments, card tokenization, and merchant payouts via Stripe.

---

## 🧩 System Overview

**Goal:** Enable secure biometric-based payments where users register their face and card, and merchants accept payments through facial recognition. Merchants receive earnings through Stripe Connect payouts.

**Components:**

* **Biometric Service** (Python – FastAPI)
* **Payment Service** (Spring Boot)
* **Flutter User App**
* **Flutter Merchant App**
* **React Admin Panel**
* **Stripe Connect (Express)** for merchant payouts
* **PostgreSQL** & **MongoDB**
* **S3 Storage**
* **API Gateway** (optional)

---

## ⚙️ MICRO SERVICE 1 – Biometric Service (FastAPI)

Handles facial recognition, embedding storage, and verification.

### Responsibilities

* Face Enrollment (User & Merchant)
* Face Verification (during payment)
* Biometric-to-User linking
* Embedding storage (encrypted)
* Metric endpoints

### Data Model (MongoDB)

* `faces` → embedding, image URL, userId
* `merchant_faces` → merchant face enrollments

### APIs

* `POST /biometric/enroll`
* `POST /biometric/verify`
* `POST /biometric/link-face`
* `DELETE /biometric/{faceId}`

---

## 💳 MICRO SERVICE 2 – Payment Service (Spring Boot)

Manages payments, card linking, merchant accounts, transaction flows, and Stripe Connect payouts.

### Responsibilities

* User & Merchant Management
* Card Tokenization (Stripe)
* Payment Initiation & Processing
* Transaction Logging
* Stripe Connect Merchant Onboarding
* Merchant Balance Calculation
* Merchant Withdrawals (Stripe Payouts)
* Admin APIs

### Stripe Integration

* **User Payments:**

  * User's card is tokenized using Stripe PaymentMethod.
  * Payments use PaymentIntent.

* **Merchant Payouts:**

  * Each merchant has a `stripeAccountId`.
  * Backend initiates transfers:

    ```
    stripe.transfers.create({ amount, currency, destination: merchant.stripeAccountId })
    ```

### Data Model (PostgreSQL)

* `users` → profile, stripeCustomerId, defaultPaymentMethod
* `merchants` → stripeAccountId, balances
* `transactions` → all payments
* `withdrawals` → payout requests
* `admins` → admin accounts

### APIs

* **User:** `/users/register`, `/users/link-card`, `/users/face-link`
* **Merchant:** `/merchant/register`, `/merchant/onboard`, `/merchant/withdraw`, `/merchant/balance`
* **Payment:** `/payment/initiate`, `/payment/verify`, `/payment/charge`
* **Admin:** `/admin/transactions`, `/admin/merchants`, `/admin/users`

---

## 📱 FRONTEND SYSTEMS

### User App (Flutter)

* Register/Login
* Face Enrollment via Biometric Service
* Stripe Card Linking (Test Mode supported)
* Scan merchant QR code
* Transaction history

### Merchant App (Flutter)

* Merchant registration & onboarding
* Stripe Connect Express onboarding
* Face scan for payments
* Payment confirmation UI
* Withdrawal requests

### Admin Panel (React)

* Dashboard
* User/Merchant analytics
* View transactions
* Manual payout approval (optional)

---

## 💸 Merchant Money Flow (Updated)

### 1. Customer pays via biometric match → PaymentIntent charges customer's saved card

### 2. Stripe holds funds in your **platform Stripe account**

### 3. Merchant’s available balance increases in your database

### 4. Merchant requests withdrawal

### 5. Backend performs:

```
stripe.transfers.create({
  amount: amountInCents,
  currency: 'usd',
  destination: merchant.stripeAccountId
});
```

### 6. Stripe sends payout to merchant's bank

---

## 🔗 INTER-SERVICE COMMUNICATION

* Payment Service → Biometric Service: Enroll/Verify face
* Payment Service → Stripe: Payments & Payouts
* User/Merchant Apps → Payment Service
* Admin Panel → Both Services

---

## ✔️ Complete Payment Flow (Updated with Stripe Connect)

1. User links card → Stripe returns payment method token
2. User face enrolled → stored in Biometric Service
3. Merchant creates payment session
4. Merchant app scans face → Biometric Service returns `userId`
5. Payment Service charges customer using Stripe
6. Transaction recorded
7. Merchant’s balance increases
8. Merchant requests withdrawal
9. Stripe sends money to merchant’s bank account

---

## 🧪 Testing with Stripe Test Mode

**Supported:**

* Card payments
* Payment failures
* Payout simulation
* Merchant onboarding
* Refunds
* Webhooks

**Not Supported:**

* Real money transfers

---

## 🚀 Development Roadmap (Updated)

### Phase 1 – Biometric & Payment Service Setup

* Base services
* DB setup
* Authentication

### Phase 2 – Stripe Setup

* Customer creation
* Card linking
* Merchant onboarding

### Phase 3 – Payment Flow

* Face verification → charge customer
* Transaction logging

### Phase 4 – Merchant Payouts

* Balance engine
* Withdrawal flow
* Stripe Transfer integration

### Phase 5 – Apps & UI Integration

* Flutter user & merchant apps
* Admin panel

---

This updated plan fully supports biometric payments AND merchant payouts using Stripe Connect Express.
