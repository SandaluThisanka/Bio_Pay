# BioPay Blockchain Audit Ledger

Complete blockchain implementation for BioPay payment system - providing transparent, immutable audit trail for all transactions.

## 🎯 Overview

This blockchain implementation records all BioPay transactions on the Ethereum blockchain (Sepolia testnet) for:
- **Transparency**: All transactions are publicly verifiable
- **Immutability**: Transaction history cannot be modified
- **Privacy**: Only hashes and IDs are stored (no sensitive data on-chain)
- **Accountability**: Clear audit trail for platform fees and merchant payments

## 📦 Components

### 1. Smart Contract (`/contracts`)
- **AuditLedger.sol**: Solidity contract for recording transaction hashes
- Features:
  - Stores transaction ID, hash, amount, timestamp, from/to IDs
  - Prevents duplicate records
  - Emits events for easy querying
  - Owner-only recording (security)

### 2. Hardhat Development Environment
- **hardhat.config.js**: Network configuration (Sepolia, localhost)
- **scripts/deploy.js**: Automated deployment script
- **test/AuditLedger.test.js**: Comprehensive test suite

### 3. Blockchain Relay Service (`/onchain-relay`)
- **Node.js + Express** server
- **ethers.js** for blockchain interaction
- REST API for recording transactions
- Features:
  - `/record-transaction`: Record single transaction
  - `/record-batch`: Batch recording
  - `/transaction/:txId`: Query transaction
  - `/stats`: Blockchain statistics
  - `/health`: Health check

### 4. Payment Service Integration
- **BlockchainAuditService.java**: Java service for blockchain calls
- **BlockchainAuditRequest/Response DTOs**
- Automatic recording after successful payments
- Async, non-blocking integration

### 5. Dashboard (`/dashboard`)
- **index.html**: Interactive web dashboard
- Features:
  - Real-time transaction viewing
  - Filter by type (payments/fees)
  - Search by transaction ID
  - Network statistics
  - Auto-refresh every 30 seconds

## 🚀 Setup Instructions

### Prerequisites
- Node.js 18+
- Java 17+ (Spring Boot)
- Ethereum wallet with Sepolia testnet ETH ([Get testnet ETH](https://sepoliafaucet.com/))
- Infura account ([Sign up](https://infura.io/))

### Step 1: Install Hardhat Dependencies

```powershell
cd blockchain
npm install
```

### Step 2: Configure Environment

Create `blockchain/.env`:

```env
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
PRIVATE_KEY=your_private_key_without_0x
ETHERSCAN_API_KEY=your_etherscan_api_key
```

### Step 3: Compile Smart Contract

```powershell
npm run compile
```

### Step 4: Run Tests

```powershell
npm test
```

### Step 5: Deploy to Sepolia

```powershell
npm run deploy:sepolia
```

**Save the contract address from deployment output!**

### Step 6: Setup Relay Service

```powershell
cd onchain-relay
npm install
```

Create `onchain-relay/.env` or use parent `.env`:

```env
RELAY_PORT=3001
```

### Step 7: Start Relay Service

```powershell
npm start
```

### Step 8: Configure Payment Service

Update `payment-service/src/main/resources/application.yml`:

```yaml
blockchain:
  enabled: true
  relay:
    url: http://localhost:3001
    timeout: 30000
```

Or set environment variables:

```env
BLOCKCHAIN_ENABLED=true
BLOCKCHAIN_RELAY_URL=http://localhost:3001
```

### Step 9: Test Integration

```bash
# Test relay health
curl http://localhost:3001/health

# Test recording (from relay directory)
node test.js
```

### Step 10: Access Dashboard

Open `blockchain/dashboard/index.html` in a web browser:
1. Enter your Sepolia RPC URL
2. Enter deployed contract address
3. Click "Connect to Blockchain"
4. View all transactions!

## 🔧 How It Works

### Transaction Flow

1. **Payment Processing** (Payment Service):
   - User scans face → Merchant processes payment
   - Banking System transfers money (off-chain)
   - Payment marked as COMPLETED

2. **Blockchain Recording** (Async):
   - PaymentService calls BlockchainAuditService
   - Two records created:
     - User → Merchant (97% of amount)
     - User → Platform (3% fee)
   - Request sent to Relay Service

3. **Relay to Blockchain**:
   - Relay computes keccak256 hash of transaction data
   - Calls smart contract `recordTransaction()`
   - Waits for confirmation
   - Returns blockchain TX hash

4. **On-Chain Storage**:
   - Transaction stored immutably
   - Event emitted for indexing
   - Can be queried by anyone

### Data Privacy

**Stored On-Chain:**
- Transaction ID (e.g., "TXN_12345")
- Hash of transaction data (keccak256)
- Amount in cents
- Unix timestamp
- From ID (e.g., "user_123")
- To ID (e.g., "merchant_456" or "platform")

**NOT Stored On-Chain:**
- User names, emails, phone numbers
- Card numbers or payment tokens
- Biometric data
- Physical addresses

## 📊 API Endpoints

### Blockchain Relay Service

#### Record Transaction
```bash
POST http://localhost:3001/record-transaction
Content-Type: application/json

{
  "txIdOffchain": "TXN_12345",
  "amount": 150000,
  "timestamp": 1732264114,
  "fromId": "user_123",
  "toId": "merchant_456"
}
```

#### Get Transaction
```bash
GET http://localhost:3001/transaction/TXN_12345
```

#### Get Statistics
```bash
GET http://localhost:3001/stats
```

#### Health Check
```bash
GET http://localhost:3001/health
```

### Payment Service

#### Check Blockchain Health
```bash
GET http://localhost:8080/api/v1/payments/blockchain/health
```

#### Get Blockchain Stats
```bash
GET http://localhost:8080/api/v1/payments/blockchain/stats
```

## 🧪 Testing

### Run Contract Tests
```powershell
cd blockchain
npm test
```

### Test Relay Service
```powershell
cd onchain-relay
npm run dev
node test.js
```

### Local Development (Hardhat Network)
```powershell
# Terminal 1: Start local node
npm run node

# Terminal 2: Deploy to local network
npm run deploy:local

# Terminal 3: Start relay (update .env with local RPC)
cd onchain-relay
npm start
```

## 📈 Monitoring

### View on Etherscan (Sepolia)
https://sepolia.etherscan.io/address/YOUR_CONTRACT_ADDRESS

### Dashboard
Open `blockchain/dashboard/index.html` in browser

### Relay Logs
Check console output from relay service for real-time recording

## 🔒 Security Considerations

1. **Private Key Security**:
   - Never commit `.env` files
   - Use environment variables in production
   - Consider using AWS KMS or similar

2. **Access Control**:
   - Only relay service can write to contract (owner)
   - Anyone can read (transparency)

3. **Gas Management**:
   - Monitor relay wallet balance
   - Set up alerts for low balance

4. **Error Handling**:
   - Blockchain failures don't block payments
   - Async recording with retry logic

## 💡 Production Deployment

### Mainnet Deployment

1. Get mainnet ETH for gas
2. Update `.env` with mainnet RPC URL
3. Deploy contract: `npm run deploy:mainnet`
4. Verify on Etherscan
5. Update relay service config
6. Monitor gas costs

### Scaling Considerations

- Use batch recording for high volume
- Consider L2 solutions (Polygon, Optimism)
- Implement off-chain indexing (The Graph)

## 📝 Troubleshooting

### "Transaction already recorded"
- Each transaction ID must be unique
- Check if already on blockchain

### "Insufficient funds for gas"
- Add more ETH to deployer wallet
- Check gas prices

### "Connection timeout"
- Check RPC URL is correct
- Verify network connectivity
- Try different RPC provider

### "Contract not found"
- Verify contract address is correct
- Check you're on the right network

## 📚 References

- [Hardhat Documentation](https://hardhat.org/docs)
- [ethers.js Documentation](https://docs.ethers.org/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Sepolia Testnet](https://sepolia.dev/)

## 🤝 Contributing

1. Test thoroughly on local network
2. Run all tests before deployment
3. Update documentation for new features
4. Follow Solidity best practices

## 📄 License

MIT License - BioPay Team 2025
