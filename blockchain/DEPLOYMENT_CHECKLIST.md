# 🚀 Blockchain Deployment Checklist

Complete checklist for deploying blockchain audit ledger to production.

## 📋 Pre-Deployment

### Environment Setup
- [ ] Node.js 18+ installed on server
- [ ] Java 17+ installed for Payment Service
- [ ] Process manager installed (PM2 recommended)
- [ ] Firewall configured (port 3001 for relay)
- [ ] SSL/TLS certificates obtained
- [ ] Domain/subdomain configured for relay

### Ethereum Setup
- [ ] Production wallet created (new, dedicated wallet)
- [ ] Private key secured in vault (AWS KMS, HashiCorp Vault, etc.)
- [ ] Sufficient ETH for deployment (check current gas prices)
- [ ] Mainnet RPC provider configured (Infura, Alchemy, QuickNode)
- [ ] Etherscan API key obtained

### Code Preparation
- [ ] All tests passing (`npm test`)
- [ ] Code reviewed and approved
- [ ] Dependencies updated to latest stable versions
- [ ] Security audit completed (optional but recommended)

## 🔐 Security Checklist

### Private Keys
- [ ] Private keys stored in secure vault (NOT in .env files)
- [ ] Environment variables used for all secrets
- [ ] `.env` files added to `.gitignore`
- [ ] No secrets committed to Git (check git history)

### Access Control
- [ ] Relay service API secured (API keys, IP whitelist)
- [ ] HTTPS enforced for all endpoints
- [ ] Rate limiting configured
- [ ] CORS properly configured
- [ ] Smart contract ownership verified

### Monitoring
- [ ] Wallet balance alerts configured
- [ ] Error monitoring setup (Sentry, CloudWatch, etc.)
- [ ] Uptime monitoring configured
- [ ] Log aggregation setup
- [ ] Gas price alerts configured

## 📦 Deployment Steps

### 1. Smart Contract Deployment

```powershell
# 1. Update .env for mainnet
MAINNET_RPC_URL=https://mainnet.infura.io/v3/YOUR_PROJECT_ID
PRIVATE_KEY=your_production_private_key

# 2. Final test on local network
npm run node  # Terminal 1
npm run deploy:local  # Terminal 2

# 3. Deploy to mainnet
npm run deploy:mainnet

# 4. SAVE CONTRACT ADDRESS IMMEDIATELY
# Store in: 
#  - Secure notes
#  - Infrastructure config
#  - Documentation
```

- [ ] Contract deployed successfully
- [ ] Contract address saved securely
- [ ] Deployment transaction confirmed
- [ ] Gas costs documented

### 2. Contract Verification

```powershell
# Verify on Etherscan
npx hardhat verify --network mainnet YOUR_CONTRACT_ADDRESS
```

- [ ] Contract verified on Etherscan
- [ ] Source code visible and matches deployment
- [ ] Contract marked as verified

### 3. Relay Service Deployment

```powershell
# 1. Install PM2
npm install -g pm2

# 2. Create PM2 ecosystem file
```

Create `ecosystem.config.js`:
```javascript
module.exports = {
  apps: [{
    name: 'biopay-blockchain-relay',
    script: './index.js',
    cwd: './onchain-relay',
    instances: 2,
    exec_mode: 'cluster',
    env: {
      NODE_ENV: 'production',
      RELAY_PORT: 3001
    }
  }]
};
```

```powershell
# 3. Start with PM2
cd onchain-relay
pm2 start ecosystem.config.js

# 4. Save PM2 config
pm2 save
pm2 startup
```

- [ ] Relay service running
- [ ] PM2 configured for auto-restart
- [ ] Logs rotating properly
- [ ] Health endpoint responding

### 4. Nginx Configuration (Optional)

```nginx
server {
    listen 443 ssl;
    server_name blockchain-relay.yourdomain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

- [ ] Nginx configured
- [ ] SSL certificates installed
- [ ] HTTPS working
- [ ] HTTP redirects to HTTPS

### 5. Payment Service Configuration

Update `application.yml`:

```yaml
blockchain:
  enabled: true
  relay:
    url: https://blockchain-relay.yourdomain.com
    timeout: 30000
```

Or environment variables:
```env
BLOCKCHAIN_ENABLED=true
BLOCKCHAIN_RELAY_URL=https://blockchain-relay.yourdomain.com
```

- [ ] Configuration updated
- [ ] Payment Service restarted
- [ ] Connection to relay verified
- [ ] Test transaction recorded

## 🧪 Post-Deployment Testing

### Functional Tests
- [ ] Record test transaction via relay API
- [ ] Verify transaction on Etherscan
- [ ] Query transaction from blockchain
- [ ] Check dashboard displays transaction
- [ ] Verify Payment Service integration

### Performance Tests
- [ ] Single transaction recording < 30s
- [ ] Batch recording works correctly
- [ ] Relay handles concurrent requests
- [ ] No memory leaks after 1000 transactions

### Error Handling
- [ ] Duplicate transaction rejected
- [ ] Invalid data rejected
- [ ] Relay recovers from network issues
- [ ] Payment Service continues if blockchain fails

## 📊 Monitoring Setup

### Metrics to Monitor
- [ ] Wallet ETH balance (alert < 0.5 ETH)
- [ ] Relay service uptime (alert < 99%)
- [ ] Transaction success rate (alert < 95%)
- [ ] Average gas cost per transaction
- [ ] Relay API response time

### Alerts to Configure
- [ ] Low wallet balance
- [ ] Relay service down
- [ ] High error rate
- [ ] Transaction failures
- [ ] Unusual gas prices

### Dashboards
- [ ] Blockchain transaction volume
- [ ] Gas cost trends
- [ ] Relay service health
- [ ] Error rate trends
- [ ] Platform fee tracking

## 📚 Documentation

- [ ] Contract address documented
- [ ] API endpoints documented
- [ ] Deployment process documented
- [ ] Rollback procedure documented
- [ ] Runbook created for on-call team

## 🔄 Backup & Recovery

- [ ] Private key backup (encrypted, multiple locations)
- [ ] Contract source code backed up
- [ ] Deployment scripts backed up
- [ ] Configuration backed up
- [ ] Recovery procedure tested

## 💰 Cost Management

### Initial Costs
- [ ] Deployment gas cost: _______ ETH
- [ ] Contract verification: FREE
- [ ] Total deployment: _______ ETH

### Ongoing Costs
- [ ] Per transaction gas: ~_______ ETH
- [ ] Daily estimate: _______ ETH
- [ ] Monthly estimate: _______ ETH
- [ ] Budget allocation confirmed

### Cost Optimization
- [ ] Batch recording evaluated
- [ ] Gas price alerts configured
- [ ] L2 solution evaluated for scaling
- [ ] Transaction compression considered

## 🚨 Rollback Plan

In case of issues:

1. **Disable blockchain recording**:
   ```yaml
   blockchain:
     enabled: false
   ```

2. **Stop relay service**:
   ```powershell
   pm2 stop biopay-blockchain-relay
   ```

3. **Payment Service continues normally** (blockchain is async, non-blocking)

- [ ] Rollback procedure tested
- [ ] Team trained on rollback
- [ ] Communication plan ready

## ✅ Go-Live Checklist

### Pre-Launch
- [ ] All above items completed
- [ ] Stakeholders notified
- [ ] Support team briefed
- [ ] Rollback plan ready
- [ ] Monitoring active

### Launch
- [ ] Enable blockchain in Payment Service
- [ ] Start relay service
- [ ] Monitor first 10 transactions
- [ ] Verify on Etherscan
- [ ] Check dashboard

### Post-Launch
- [ ] Monitor for 24 hours
- [ ] Review error logs
- [ ] Check gas costs
- [ ] Verify all transactions recorded
- [ ] Collect team feedback

## 📞 Emergency Contacts

- Infrastructure Team: _______________
- Blockchain Expert: _______________
- Payment Service Team: _______________
- On-Call Engineer: _______________

## 📝 Sign-Off

- [ ] Development Team Lead: _____________ Date: _______
- [ ] Security Review: _____________ Date: _______
- [ ] DevOps Team: _____________ Date: _______
- [ ] Product Owner: _____________ Date: _______

## 🎉 Success Criteria

- ✅ Contract deployed and verified
- ✅ Relay service running with 99%+ uptime
- ✅ All transactions recorded successfully
- ✅ Dashboard showing real-time data
- ✅ Payment Service integration working
- ✅ Monitoring and alerts active
- ✅ Team trained and confident

**Deployment Complete! 🚀**

---

**Remember**: Blockchain transactions are permanent. Double-check everything before deploying to mainnet!
