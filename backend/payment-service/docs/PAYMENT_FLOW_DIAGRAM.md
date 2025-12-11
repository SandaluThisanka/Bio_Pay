# BioPay Payment Flow Diagram

## Payment Processing Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         PAYMENT INITIATION                                  │
│                                                                             │
│  User App          →        Payment Service        →      Database         │
│  "Pay 10,000 LKR"          Create Transaction             PENDING          │
│                            sessionId returned                               │
└─────────────────────────────────────────────────────────────────────────────┘
                                      ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                      BIOMETRIC VERIFICATION                                 │
│                                                                             │
│  Merchant App      →    Payment Service    →    Biometric Service          │
│  Face Scan                Verify Request          Face Recognition         │
│                                                   ✓ Verified                │
└─────────────────────────────────────────────────────────────────────────────┘
                                      ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                    PAYMENT PROCESSING (3 STEPS)                             │
│                                                                             │
│  STEP 1: USER → MERCHANT (Full Amount)                                     │
│  ┌──────────┐                          ┌──────────┐                        │
│  │   User   │    10,000 LKR           │ Merchant │                        │
│  │  Card    │  ─────────────────────→  │   Card   │                        │
│  │ 50,000   │                          │ 10,000   │                        │
│  └──────────┘                          └──────────┘                        │
│   Banking API: POST /api/external/transfer                                 │
│   {senderToken: userToken, receiverToken: merchantToken, amount: 10000}    │
│                                                                             │
│                             ↓                                               │
│                                                                             │
│  STEP 2: MERCHANT → PLATFORM (3% Fee)                                      │
│  ┌──────────┐                          ┌──────────┐                        │
│  │ Merchant │      300 LKR             │  BioPay  │                        │
│  │   Card   │  ─────────────────────→  │ Platform │                        │
│  │  9,700   │                          │1,000,300 │                        │
│  └──────────┘                          └──────────┘                        │
│   Banking API: POST /api/external/transfer                                 │
│   {senderToken: merchantToken, receiverToken: platformToken, amount: 300}  │
│                                                                             │
│                             ↓                                               │
│                                                                             │
│  STEP 3: UPDATE BALANCES                                                   │
│  ┌────────────────────────────────────────────┐                            │
│  │ Payment Service Database                   │                            │
│  │ - Transaction Status: COMPLETED            │                            │
│  │ - Merchant Balance: +9,700 LKR            │                            │
│  │ - Completion Timestamp: Now                │                            │
│  └────────────────────────────────────────────┘                            │
└─────────────────────────────────────────────────────────────────────────────┘
                                      ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                          FINAL STATE                                        │
│                                                                             │
│  User Balance (Banking):     40,000 LKR  (-10,000)                         │
│  Merchant Balance (Banking):  9,700 LKR  (+9,700 in card)                  │
│  Merchant Balance (BioPay):   9,700 LKR  (tracked for withdrawal)          │
│  Platform Balance (Banking):  1,000,300 LKR  (+300)                        │
│  Transaction Status:          COMPLETED                                    │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Refund Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         REFUND PROCESSING                                   │
│                                                                             │
│  STEP 1: PLATFORM → MERCHANT (3% Fee Return)                               │
│  ┌──────────┐                          ┌──────────┐                        │
│  │  BioPay  │      300 LKR             │ Merchant │                        │
│  │ Platform │  ─────────────────────→  │   Card   │                        │
│  │1,000,000 │                          │ 10,000   │                        │
│  └──────────┘                          └──────────┘                        │
│   Banking API: POST /api/external/transfer                                 │
│                                                                             │
│                             ↓                                               │
│                                                                             │
│  STEP 2: MERCHANT → USER (Full Amount)                                     │
│  ┌──────────┐                          ┌──────────┐                        │
│  │ Merchant │    10,000 LKR            │   User   │                        │
│  │   Card   │  ─────────────────────→  │   Card   │                        │
│  │     0    │                          │  50,000  │                        │
│  └──────────┘                          └──────────┘                        │
│   Banking API: POST /api/external/transfer                                 │
│                                                                             │
│                             ↓                                               │
│                                                                             │
│  STEP 3: UPDATE BALANCES                                                   │
│  ┌────────────────────────────────────────────┐                            │
│  │ Payment Service Database                   │                            │
│  │ - Transaction Status: REFUNDED             │                            │
│  │ - Merchant Balance: -9,700 LKR            │                            │
│  │ - Failure Reason: Refund reason            │                            │
│  └────────────────────────────────────────────┘                            │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## System Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         BioPay Payment System                               │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                    ┌─────────────────┼─────────────────┐
                    │                 │                 │
                    ▼                 ▼                 ▼
           ┌─────────────┐   ┌─────────────┐   ┌─────────────┐
           │   User App  │   │ Merchant App│   │  Admin App  │
           │  (Flutter)  │   │  (Flutter)  │   │  (React)    │
           └──────┬──────┘   └──────┬──────┘   └──────┬──────┘
                  │                 │                 │
                  └─────────────────┼─────────────────┘
                                    │
                                    ▼
                          ┌──────────────────┐
                          │  Payment Service │
                          │  (Spring Boot)   │
                          └────────┬─────────┘
                                   │
                 ┌─────────────────┼─────────────────┐
                 │                 │                 │
                 ▼                 ▼                 ▼
        ┌────────────────┐ ┌─────────────┐ ┌────────────────┐
        │Banking System  │ │  Biometric  │ │   PostgreSQL   │
        │   (Node.js)    │ │   Service   │ │   Database     │
        │                │ │   (Python)  │ │                │
        │ ┌────────────┐ │ │             │ │ ┌────────────┐ │
        │ │   User     │ │ │  AWS        │ │ │Transactions│ │
        │ │   Cards    │ │ │ Rekognition │ │ │   Users    │ │
        │ │            │ │ │             │ │ │  Merchants │ │
        │ │ Merchant   │ │ │  Face       │ │ │ Withdrawals│ │
        │ │   Cards    │ │ │ Matching    │ │ └────────────┘ │
        │ │            │ │ │             │ │                │
        │ │ Platform   │ │ │             │ │                │
        │ │   Card     │ │ │             │ │                │
        │ └────────────┘ │ └─────────────┘ └────────────────┘
        └────────────────┘
              │
         MongoDB Database
         ├── Users
         ├── Cards (Encrypted)
         ├── Transactions
         └── PaymentTokens
```

---

## Payment Token Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    CARD LINKING AND TOKEN GENERATION                        │
└─────────────────────────────────────────────────────────────────────────────┘

1. USER LINKS CARD
   User App  →  Payment Service  →  Banking System
   {cardNumber, cvv, expiry}        POST /api/external/verify-card
                                    Returns: paymentToken
                    ↓
            Store in User.stripeCustomerId

2. MERCHANT LINKS CARD
   Merchant App  →  Payment Service  →  Banking System
   {cardNumber, cvv, expiry}            POST /api/external/verify-card
                                        Returns: paymentToken
                        ↓
            Store in Merchant.stripeAccountId

3. PLATFORM CARD (One-time Setup)
   Admin/Setup  →  Banking System
   {platformCardNumber, cvv, expiry}   POST /api/external/verify-card
                                       Returns: platformToken (permanent)
                    ↓
            Configure in application.yml
            BIOPAY_PLATFORM_TOKEN=... (never expires)

┌─────────────────────────────────────────────────────────────────────────────┐
│                         PAYMENT PROCESSING                                  │
└─────────────────────────────────────────────────────────────────────────────┘

Payment Service has 3 tokens:
├── userToken (from User.stripeCustomerId)
├── merchantToken (from Merchant.stripeAccountId)
└── platformToken (from application config)

Uses Banking API transfers:
├── Transfer 1: userToken → merchantToken (full amount)
└── Transfer 2: merchantToken → platformToken (3% fee)
```

---

## Balance Tracking

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      DUAL BALANCE TRACKING                                  │
└─────────────────────────────────────────────────────────────────────────────┘

BANKING SYSTEM (Source of Truth for Funds)
├── User Card Balance: Actual money in user's card
├── Merchant Card Balance: Actual money in merchant's card
└── Platform Card Balance: Actual platform fees collected

PAYMENT SERVICE (Tracking for Business Logic)
├── Merchant.availableBalance: Net amount merchant can withdraw
│   - Updated with 97% of each transaction
│   - Reduced when withdrawal approved
│   - Used for withdrawal validation
│
└── Transaction Records: Complete payment history
    - Full transaction amount
    - Status tracking
    - Timestamps

FLOW:
Payment of 10,000 LKR
├── Banking: User -10,000, Merchant +10,000, Platform receives +300
├── Banking: Merchant final: 9,700 LKR (after platform fee)
└── Payment Service: Merchant.availableBalance +9,700 LKR
```

---

## Error Handling Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    PAYMENT ERROR SCENARIOS                                  │
└─────────────────────────────────────────────────────────────────────────────┘

SCENARIO 1: User-to-Merchant Transfer Fails
├── Step 1 FAILS (User → Merchant)
├── Transaction marked as FAILED
├── No Step 2 (Platform fee not collected)
├── No balance updates
└── Return error to client

SCENARIO 2: Platform Fee Transfer Fails
├── Step 1 SUCCESS (User → Merchant)
├── Step 2 FAILS (Merchant → Platform)
├── Transaction still marked as COMPLETED
├── Warning logged for reconciliation
├── Merchant balance updated with 97%
└── Manual reconciliation may be needed

SCENARIO 3: Platform Token Not Configured
├── Step 1 SUCCESS (User → Merchant)
├── Step 2 SKIPPED (No platform token)
├── Warning logged
├── Transaction marked as COMPLETED
├── Merchant balance updated with 97%
└── Platform fees not collected

SCENARIO 4: Invalid Token
├── Banking API returns error (token not found)
├── Transfer fails
├── Transaction marked as FAILED
└── User/Merchant must re-link card to get new token
```

---

## Legend

```
Symbols Used:
→   Data/Money Flow
│   Vertical Connection
├── Branch/Option
└── End of Branch
┌─┐ Box/Container
▼   Flow Direction
✓   Success/Verified
```
