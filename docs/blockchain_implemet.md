# Prompt for GitHub Copilot: Blockchain Audit Ledger Integration

This prompt guides GitHub Copilot to generate the blockchain audit ledger feature for your biometric payment system.

---

# **🎯 Project Goal**
Add a **blockchain-based audit ledger** to record all financial transactions between:
- Users → Merchants (97% of amount)
- Users → Platform (3% fee)

Blockchain provides **transparency**, **immutability**, and **verification** of all transactions.

We will use:
- **Solidity** for smart contract
- **Hardhat** for dev environment
- **Sepolia Testnet** for deployment
- **Node.js (ethers.js)** relay service for writing to blockchain
- Integrated with **Spring Boot Payment Service**

---

# **🧠 Key Idea**
Money movement happens **off-chain** in the fake Banking System.
Blockchain stores only a **secure, privacy-safe audit log** of the transaction.

We store on-chain:
- `txIdOffchain` (transaction ID from PaymentService)
- `hash` of the full transaction JSON (for proof without revealing sensitive data)
- `amount`
- `timestamp`
- `fromId` (user ID or sender)
- `toId` (merchant or platform)
- Emitted as blockchain events

This ensures:
- Transparency for merchants and platform
- Proof that PaymentService cannot modify transaction history
- No private/PII data leaked on-chain

---

# **📦 What Copilot Should Generate**

## **1. Solidity Smart Contract: `AuditLedger.sol`**
Features:
- Stores transaction hashes + off-chain IDs
- Emits `TransactionRecorded` event
- Prevents duplicate records
- Uses `Ownable` (OpenZeppelin)
- Function: `recordTransaction()`

## **2. Hardhat Project Structure**
```
/contracts
/scripts/deploy.js
/hardhat.config.js
/test/AuditLedger.test.js
```

Should include:
- Sepolia network config
- dotenv support
- Compilation & test scripts

## **3. Deployment Script**
Copilot should generate a script that:
- Loads private key & RPC URL
- Deploys contract to Sepolia
- Prints contract address

## **4. Node.js On-chain Relay**
A lightweight relay that:
- Accepts POST requests from PaymentService
- Computes `keccak256` hash of transaction JSON
- Calls `recordTransaction()` on the smart contract
- Uses ethers.js

Structure:
```
/onchain-relay/index.js
/onchain-relay/package.json
```

## **5. Example API for PaymentService → Relay**
JSON body:
```json
{
  "txIdOffchain": "txn_12345",
  "amount": 1500,
  "timestamp": 1732264114,
  "fromId": "user_abc",
  "toId": "merchant_xyz"
}
```

Relay returns:
```json
{
  "status": "ok",
  "txHash": "0xabc123..."
}
```

## **6. Spring Boot Integration Snippet**
Copilot should generate:
- A Java service that calls the relay using `WebClient` or `RestTemplate`
- Called immediately **after** Banking System confirms transfer

## **7. Dashboard UI (Optional)**
Copilot can generate a simple HTML/JS page using ethers.js to read:
- Past `TransactionRecorded` events
- Show merchant history
- Show platform fees history

---

# **🛡 Privacy & Security Rules**
Make Copilot follow these:
- Never put raw card numbers or user PII on-chain
- Only store hashed transaction data (keccak256)
- Use environment variables for private keys
- Never expose private keys in source

---

# **🧩 Final Deliverables Copilot Should Produce**
1. Solidity contract
2. Hardhat config + deploy script
3. Relay server (Node.js + ethers.js)
4. Example REST call from Spring Boot
5. Optional dashboard for reading events

This prompt instructs GitHub Copilot to auto-generate all components needed for blockchain audit ledger integration.

