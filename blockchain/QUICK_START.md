# 🚀 Quick Start Guide - Blockchain Audit Ledger

Get your blockchain audit ledger up and running in 10 minutes!

## ✅ Prerequisites Checklist

- [ ] Node.js 18+ installed
- [ ] Java 17+ installed (for Payment Service)
- [ ] Git installed
- [ ] Ethereum wallet with Sepolia testnet ETH
- [ ] Infura account (free tier works)

## 📋 Step-by-Step Setup

### 1️⃣ Get Testnet ETH (2 minutes)

1. Create/use existing Ethereum wallet (MetaMask recommended)
2. Switch to Sepolia testnet
3. Get free testnet ETH: https://sepoliafaucet.com/
4. You need ~0.1 ETH for deployment and testing

### 2️⃣ Setup Infura (1 minute)

1. Sign up at https://infura.io/
2. Create new project → Web3 API
3. Copy your Project ID
4. Your RPC URL will be: `https://sepolia.infura.io/v3/YOUR_PROJECT_ID`

### 3️⃣ Install & Configure (2 minutes)

```powershell
# Navigate to blockchain folder
cd blockchain

# Install dependencies
npm install

# Create .env file
Copy-Item .env.example .env

# Edit .env with your details
notepad .env
```

In `.env`, update:
```env
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_ACTUAL_PROJECT_ID
PRIVATE_KEY=your_wallet_private_key_without_0x
```

### 4️⃣ Deploy Smart Contract (2 minutes)

```powershell
# Compile contract
npm run compile

# Run tests (optional but recommended)
npm test

# Deploy to Sepolia
npm run deploy:sepolia
```

**IMPORTANT**: Save the contract address shown in output!

Example output:
```
✅ AuditLedger deployed to: 0x1234567890abcdef1234567890abcdef12345678
```

### 5️⃣ Setup Relay Service (1 minute)

```powershell
# Navigate to relay folder
cd onchain-relay

# Install dependencies
npm install

# Start relay (it will use parent .env)
npm start
```

You should see:
```
✅ Blockchain connection initialized
📍 Contract address: 0x123...
🚀 Server running on port 3001
```

### 6️⃣ Configure Payment Service (1 minute)

Open `payment-service/src/main/resources/application.yml` and add:

```yaml
blockchain:
  enabled: true
  relay:
    url: http://localhost:3001
```

Or set environment variables:
```env
BLOCKCHAIN_ENABLED=true
BLOCKCHAIN_RELAY_URL=http://localhost:3001
```

### 7️⃣ Test Everything (1 minute)

```powershell
# Test relay health
curl http://localhost:3001/health

# Should return:
# {"status":"ok","blockchain":{"connected":true, ...}}
```

Test recording a transaction:
```powershell
cd onchain-relay
node test.js
```

### 8️⃣ View Dashboard (30 seconds)

1. Open `blockchain/dashboard/index.html` in browser
2. Enter RPC URL: `https://sepolia.infura.io/v3/YOUR_PROJECT_ID`
3. Enter Contract Address: `0x...` (from step 4)
4. Click "Connect to Blockchain"
5. See your transactions! 🎉

## 🎯 Verify It's Working

### Make a Test Payment

1. Run your BioPay system
2. Make a payment through merchant app
3. Check relay logs - you should see:
   ```
   📝 Recording transaction: TXN_xxxxx
   ✅ Transaction confirmed in block: 12345
   ```

### View on Blockchain

1. Go to https://sepolia.etherscan.io/
2. Search for your contract address
3. Click "Events" tab
4. See `TransactionRecorded` events! 🔥

## 🔧 Common Issues

### "Insufficient funds"
**Fix**: Add more Sepolia ETH to your wallet from faucet

### "Invalid RPC URL"
**Fix**: Check Infura project ID is correct and has Sepolia enabled

### "Contract not found"
**Fix**: Verify you deployed to Sepolia (not localhost) and using correct address

### "Connection refused to relay"
**Fix**: Make sure relay service is running (`npm start` in onchain-relay folder)

## 📊 What Happens During Payment?

```
User Payment (LKR 1,500.00)
     ↓
[PaymentService] ✅ Payment Success
     ↓
[BlockchainAuditService] 📝 Record on blockchain
     ↓
[Relay Service] 🔄 Send to blockchain
     ↓
[Smart Contract] 💾 Store immutably
     ↓
✨ 2 records created:
   - User → Merchant: LKR 1,455.00 (97%)
   - User → Platform: LKR 45.00 (3% fee)
```

## 🎓 Next Steps

1. ✅ **Production Deployment**: Follow `DEPLOYMENT_CHECKLIST.md`
2. 📊 **Monitor**: Set up alerts for relay service
3. 🔐 **Security**: Move private keys to secure vault
4. 📈 **Scale**: Consider L2 solutions for high volume

## 💡 Pro Tips

- **Save Gas**: Use batch recording for multiple transactions
- **Monitor Costs**: Track gas usage via Etherscan
- **Backup**: Keep contract address and deployment info safe
- **Test First**: Always test on Sepolia before mainnet

## 🆘 Need Help?

- Check logs: `npm start` shows detailed relay logs
- Run tests: `npm test` verifies contract works
- Health check: `curl http://localhost:3001/health`
- View on chain: https://sepolia.etherscan.io/address/YOUR_CONTRACT

## 🎉 Success Indicators

✅ Contract deployed to Sepolia
✅ Relay service running on port 3001
✅ Payment Service connected to relay
✅ Dashboard shows transactions
✅ Events visible on Etherscan

**Congratulations! Your blockchain audit ledger is live! 🚀**
