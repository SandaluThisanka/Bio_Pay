# 🏗️ Blockchain Architecture Diagram

## System Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          BioPay Payment System                              │
│                        with Blockchain Audit Layer                          │
└─────────────────────────────────────────────────────────────────────────────┘

                              ┌──────────────┐
                              │   Customer   │
                              │  (Face Scan) │
                              └──────┬───────┘
                                     │
                                     ▼
                        ┌────────────────────────┐
                        │   Merchant App         │
                        │  (Flutter/Android)     │
                        └────────┬───────────────┘
                                 │ QR Code + Face Data
                                 ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                         Payment Service (Spring Boot)                      │
│  ┌─────────────────────────────────────────────────────────────────────┐  │
│  │  1. Face Verification (Biometric Service)                           │  │
│  │  2. Banking Transfer (Fake Banking System)                          │  │
│  │     - User → Merchant (97%)                                         │  │
│  │     - Merchant → Platform (3% fee)                                  │  │
│  │  3. Mark Transaction COMPLETED                                      │  │
│  └─────────────────────────────────────────────────────────────────────┘  │
│                                 │                                          │
│                                 ▼                                          │
│  ┌─────────────────────────────────────────────────────────────────────┐  │
│  │         BlockchainAuditService (Java)                               │  │
│  │  - recordTransactionAsync(txId, amount, userId, merchantId)         │  │
│  │  - recordPlatformFeeAsync(txId, feeAmount, userId)                  │  │
│  │  - Calls Blockchain Relay via HTTP                                  │  │
│  └─────────────────────────────────────────────────────────────────────┘  │
└────────────────────┬───────────────────────────────────────────────────────┘
                     │ HTTP POST
                     │ {"txIdOffchain": "TXN_123", "amount": 145500, ...}
                     ▼
┌────────────────────────────────────────────────────────────────────────────┐
│              Blockchain Relay Service (Node.js + Express)                  │
│  ┌─────────────────────────────────────────────────────────────────────┐  │
│  │  1. Validate request data                                           │  │
│  │  2. Check for duplicates                                            │  │
│  │  3. Compute keccak256 hash of transaction                           │  │
│  │  4. Call smart contract: recordTransaction()                        │  │
│  │  5. Wait for blockchain confirmation                                │  │
│  │  6. Return blockchain TX hash                                       │  │
│  └─────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  API Endpoints:                                                             │
│  - POST /record-transaction                                                 │
│  - POST /record-batch                                                       │
│  - GET  /transaction/:txId                                                  │
│  - GET  /stats                                                              │
│  - GET  /health                                                             │
└────────────────────┬────────────────────────────────────────────────────────┘
                     │ Web3/ethers.js
                     │ contract.recordTransaction(txId, hash, amount, ...)
                     ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                      Ethereum Blockchain (Sepolia/Mainnet)                 │
│  ┌─────────────────────────────────────────────────────────────────────┐  │
│  │                    AuditLedger Smart Contract                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐ │  │
│  │  │  struct TransactionRecord {                                     │ │  │
│  │  │    string txIdOffchain;     // "TXN_12345"                     │ │  │
│  │  │    bytes32 dataHash;        // keccak256(tx data)              │ │  │
│  │  │    uint256 amount;          // 145500 (in cents)               │ │  │
│  │  │    uint256 timestamp;       // Unix timestamp                  │ │  │
│  │  │    string fromId;           // "user_42"                       │ │  │
│  │  │    string toId;             // "merchant_7" or "platform"      │ │  │
│  │  │    bool exists;             // Duplicate check                 │ │  │
│  │  │  }                                                              │ │  │
│  │  └────────────────────────────────────────────────────────────────┘ │  │
│  │                                                                       │  │
│  │  Events Emitted:                                                      │  │
│  │  - TransactionRecorded(txId, hash, amount, timestamp, from, to)      │  │
│  └─────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ✅ IMMUTABLE - Cannot be changed or deleted                                │
│  ✅ TRANSPARENT - Anyone can read and verify                                │
│  ✅ TIMESTAMPED - Blockchain timestamp proves "when"                        │
│  ✅ SECURE - Cryptographically signed and verified                          │
└────────────────────┬────────────────────────────────────────────────────────┘
                     │ Event Logs / Read-only queries
                     ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                         Blockchain Dashboard (Web)                          │
│  ┌─────────────────────────────────────────────────────────────────────┐  │
│  │  - Connect directly to blockchain (ethers.js)                       │  │
│  │  - Read TransactionRecorded events                                  │  │
│  │  - Display transaction history                                      │  │
│  │  - Filter: Payments vs Platform Fees                                │  │
│  │  - Search by transaction ID                                         │  │
│  │  - Real-time updates (auto-refresh)                                 │  │
│  └─────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  Accessible by:                                                             │
│  - Merchants (verify their payments)                                        │
│  - Auditors (review platform fees)                                          │
│  - Platform admins (monitor all transactions)                               │
│  - Public (transparency)                                                    │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Data Flow: Single Payment Example

```
Payment: User pays merchant LKR 1,500.00

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 1: Payment Processing (OFF-CHAIN)                                 │
├─────────────────────────────────────────────────────────────────────────┤
│ 1. User scans face at merchant                                         │
│ 2. Biometric verification: ✅ User identified                           │
│ 3. Banking System Transfer:                                            │
│    - User account → Merchant account: LKR 1,500.00                     │
│    - Merchant account → Platform account: LKR 45.00 (3%)               │
│ 4. Transaction status: COMPLETED                                       │
└─────────────────────────────────────────────────────────────────────────┘
                                   ↓
┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 2: Blockchain Recording (ON-CHAIN)                                │
├─────────────────────────────────────────────────────────────────────────┤
│ Record 1: User → Merchant                                              │
│ {                                                                       │
│   "txIdOffchain": "TXN_abc123",                                        │
│   "amount": 145500,              // LKR 1,455 (97%)                    │
│   "timestamp": 1732264114,                                             │
│   "fromId": "user_42",                                                 │
│   "toId": "merchant_7",                                                │
│   "dataHash": "0xabcdef..."      // keccak256 of full data             │
│ }                                                                       │
│ ✅ Recorded in block #5,234,567 - TX: 0xabc123...                      │
│                                                                         │
│ Record 2: User → Platform (Fee)                                        │
│ {                                                                       │
│   "txIdOffchain": "TXN_abc123_FEE",                                    │
│   "amount": 4500,                // LKR 45 (3%)                        │
│   "timestamp": 1732264114,                                             │
│   "fromId": "user_42",                                                 │
│   "toId": "platform",                                                  │
│   "dataHash": "0xdef456..."                                            │
│ }                                                                       │
│ ✅ Recorded in block #5,234,568 - TX: 0xdef456...                      │
└─────────────────────────────────────────────────────────────────────────┘
```

## Security & Privacy Model

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         DATA STORED ON BLOCKCHAIN                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ✅ PUBLIC (Safe to expose):                                            │
│     • Transaction ID: "TXN_abc123"                                     │
│     • Amount: 145500 (just a number, no context)                       │
│     • Timestamp: 1732264114                                            │
│     • Generic IDs: "user_42", "merchant_7"                             │
│     • Hash: 0xabcdef... (irreversible)                                 │
│                                                                         │
│  ❌ PRIVATE (Stored off-chain only):                                    │
│     • User: Name, Email, Phone, Address                                │
│     • Card: Number, CVV, Expiry                                        │
│     • Biometric: Face data, embeddings                                 │
│     • Merchant: Business details, owner info                           │
│                                                                         │
│  🔐 VERIFICATION:                                                       │
│     • Hash proves data integrity                                       │
│     • Cannot reverse hash to get original data                         │
│     • Anyone can verify hash matches transaction                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

## Component Interaction Matrix

```
┌───────────────────┬──────────┬──────────┬──────────┬──────────┐
│                   │ Payment  │ Blockchain│  Relay   │  Smart   │
│                   │ Service  │   Audit   │ Service  │ Contract │
├───────────────────┼──────────┼──────────┼──────────┼──────────┤
│ Payment Service   │    -     │   Calls  │    -     │    -     │
│ Blockchain Audit  │  Called  │    -     │   HTTP   │    -     │
│ Relay Service     │    -     │ Responds │    -     │  Web3    │
│ Smart Contract    │    -     │    -     │  Called  │    -     │
│ Dashboard         │    -     │    -     │    -     │   Reads  │
└───────────────────┴──────────┴──────────┴──────────┴──────────┘

Technology Stack:
- Payment Service:     Java 21 + Spring Boot
- Blockchain Audit:    Java + WebClient (reactive)
- Relay Service:       Node.js + Express + ethers.js
- Smart Contract:      Solidity 0.8.20 + OpenZeppelin
- Dashboard:           HTML + CSS + JavaScript + ethers.js
```

## Deployment Topology

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          PRODUCTION ENVIRONMENT                         │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────┐         ┌──────────────────┐        ┌───────────────┐
│  Payment Service │────────▶│  Blockchain Relay│───────▶│   Ethereum    │
│   (Spring Boot)  │  HTTPS  │    (Node.js)     │  Web3  │   Mainnet     │
│   Port: 8080     │         │   Port: 3001     │        │               │
└──────────────────┘         └──────────────────┘        └───────────────┘
        │                            │                           │
        │                            │                           │
        ▼                            ▼                           ▼
┌──────────────────┐         ┌──────────────────┐        ┌───────────────┐
│   PostgreSQL DB  │         │   PM2 Process    │        │  Contract:    │
│   (Transactions) │         │    Manager       │        │  0xABC123...  │
└──────────────────┘         └──────────────────┘        └───────────────┘
                                                                  │
                                                                  │
                                                                  ▼
                                                          ┌───────────────┐
                                                          │  Dashboard    │
                                                          │ (Static HTML) │
                                                          │  Public View  │
                                                          └───────────────┘

Monitoring:
- Payment Service: Spring Actuator + Logs
- Relay Service: PM2 + Winston Logs
- Blockchain: Etherscan + Event Monitoring
- Wallet: Balance alerts (< 0.5 ETH)
```

## Transaction Lifecycle States

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      TRANSACTION STATE MACHINE                          │
└─────────────────────────────────────────────────────────────────────────┘

Payment Service (Off-chain):
  PENDING → PROCESSING → COMPLETED
                      ↓
                   FAILED

Blockchain (On-chain):
  NOT_RECORDED → RECORDING → CONFIRMED
                          ↓
                    PERMANENTLY_STORED

Timeline:
  T+0s:   User scans face, payment initiated (PENDING)
  T+2s:   Face verified, bank transfer started (PROCESSING)
  T+5s:   Bank confirms, payment completed (COMPLETED)
  T+6s:   Blockchain recording initiated (NOT_RECORDED)
  T+10s:  Transaction sent to blockchain (RECORDING)
  T+30s:  Block mined, transaction confirmed (CONFIRMED)
  T+∞:    Forever stored on blockchain (PERMANENTLY_STORED)
```

## Error Handling & Recovery

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         ERROR SCENARIOS                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│ 1. Blockchain Relay Down:                                              │
│    ❌ Payment Service → Relay: Connection refused                      │
│    ✅ Payment still completes (blockchain is async)                    │
│    ✅ Retry logic attempts 3x with backoff                             │
│    ⚠️  Log error, alert admin                                          │
│                                                                         │
│ 2. Low ETH Balance:                                                     │
│    ❌ Relay → Blockchain: Insufficient funds for gas                   │
│    ✅ Payment already completed                                        │
│    ⚠️  Alert: Add ETH to wallet                                        │
│    🔄 Retry when balance restored                                      │
│                                                                         │
│ 3. Duplicate Transaction:                                              │
│    ❌ Smart Contract: "Transaction already recorded"                   │
│    ✅ Idempotent - no harm done                                        │
│    ℹ️  Return existing blockchain TX hash                             │
│                                                                         │
│ 4. Network Congestion:                                                 │
│    ⏳ Blockchain confirmation delayed                                  │
│    ✅ Payment already completed                                        │
│    ⏰ Wait for confirmation (may take minutes)                         │
│    📊 Monitor gas prices, adjust as needed                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘

CRITICAL PRINCIPLE:
  Payment success ≠ Blockchain recording success
  Blockchain is audit/transparency layer, not payment execution layer
```

## Gas Cost Analysis

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          GAS COST BREAKDOWN                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│ Contract Deployment:                                                    │
│   Estimated: ~500,000 gas                                              │
│   Cost @ 50 gwei: ~0.025 ETH (~$50-100 depending on ETH price)         │
│   ONE-TIME COST                                                         │
│                                                                         │
│ Per Transaction Recording:                                             │
│   Estimated: ~100,000 gas                                              │
│   Cost @ 50 gwei: ~0.005 ETH (~$10-20 per transaction)                 │
│   RECURRING COST                                                        │
│                                                                         │
│ Daily Volume Estimate (100 transactions/day):                          │
│   Gas: 100 tx × 100,000 = 10,000,000 gas                              │
│   Cost @ 50 gwei: ~0.5 ETH/day (~$1,000-2,000/day)                    │
│   Monthly: ~15 ETH (~$30,000-60,000/month)                             │
│                                                                         │
│ OPTIMIZATION OPTIONS:                                                   │
│   • Batch recording (10x cheaper per transaction)                      │
│   • L2 solutions like Polygon (100x cheaper)                           │
│   • Off-peak hours (lower gas prices)                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

**Architecture Benefits:**
- ✅ **Separation of Concerns**: Payment ≠ Audit
- ✅ **Async & Non-blocking**: No payment delays
- ✅ **Fault Tolerant**: Blockchain errors don't affect payments
- ✅ **Scalable**: Can switch to L2 or batch mode
- ✅ **Transparent**: Public verification
- ✅ **Privacy-Safe**: No PII on chain
- ✅ **Immutable**: Permanent audit trail

*Architecture designed for BioPay Biometric Payment System - 2025*
