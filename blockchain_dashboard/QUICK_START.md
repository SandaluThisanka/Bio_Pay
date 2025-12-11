# 🚀 Quick Start Guide - BioPay Blockchain Dashboard

## ⚡ Quick Setup (5 Minutes)

### Step 1: Configure Your Blockchain Connection

Edit the `.env` file in the `blockchain_dashboard` folder:

```env
VITE_RPC_URL=https://sepolia.infura.io/v3/YOUR_PROJECT_ID
VITE_CONTRACT_ADDRESS=0xYourSmartContractAddress
```

**Where to get these:**
- **RPC URL**: Sign up at [Infura](https://infura.io/) or [Alchemy](https://www.alchemy.com/) and get your API key
- **Contract Address**: Get this from your deployed BioPay smart contract on the blockchain

### Step 2: Start the Dashboard

```bash
cd blockchain_dashboard
npm run dev
```

Open your browser to: **http://localhost:5173**

### Step 3: Connect to Blockchain

1. The dashboard will load with pre-filled values from your `.env` file
2. Click the **"🔌 Connect to Blockchain"** button
3. Wait for the connection confirmation
4. View your transaction history!

## 🎨 What You'll See

### Cyberpunk Themed Interface
- **Animated grid background** with glowing effects
- **Glass morphism cards** with neon borders
- **Real-time statistics** displayed in neon colors
- **Transaction cards** with hover effects

### Dashboard Sections

#### 1. Configuration Panel (Top)
- RPC URL input
- Contract Address input
- Connect button

#### 2. Statistics Grid
- **Total Transactions** - Total count of all transactions
- **Current Block** - Latest block number on the network
- **Network** - Network name (e.g., "sepolia")

#### 3. Transaction History
- **Filters**:
  - Filter by type (All, Payments, Platform Fees)
  - Search by Transaction ID
- **Auto-refresh** every 30 seconds
- **Manual refresh** button

#### 4. Transaction Cards
Each card shows:
- 💳 Transaction ID
- 💰 Amount in LKR
- 👤 From address
- 👤 To address
- 🕐 Timestamp
- 🔐 Data hash (truncated)

## 🎯 Color Coding

| Color | Meaning |
|-------|---------|
| 🔵 **Cyan (#00E5FF)** | Regular payment transactions |
| 🟣 **Violet (#7C4DFF)** | Platform fee transactions |
| 🟢 **Green (#00FF7F)** | Success messages |
| 🔴 **Pink (#FF008C)** | Error messages |

## 🔧 Troubleshooting

### "Failed to connect" Error
- ✅ Check your RPC URL is valid
- ✅ Verify your internet connection
- ✅ Ensure the contract address is correct
- ✅ Check if the network is online

### "No transactions found"
- This means there are currently no transactions recorded on the contract
- Make a test payment to see it appear

### Console Errors
- Open browser DevTools (F12)
- Check the Console tab for detailed error messages
- Verify all dependencies are installed: `npm install`

## 📱 Browser Compatibility

Tested and working on:
- ✅ Chrome/Edge (Recommended)
- ✅ Firefox
- ✅ Safari
- ✅ Brave

## 🔐 Security Reminders

1. **Never share** your `.env` file
2. **Never commit** `.env` to git (already in .gitignore)
3. **Use read-only** RPC endpoints when possible
4. **Keep your API keys** secure

## 🎨 Customization

### Change Colors
Edit `src/index.css` and modify the CSS variables:

```css
:root {
  --bg-void: #0A0F1F;
  --neon-cyan: #00E5FF;
  --neon-violet: #7C4DFF;
  /* ... etc */
}
```

### Change Fonts
Edit `index.html` and update the Google Fonts link

### Modify Auto-refresh Interval
Edit `src/App.tsx`, line with `setInterval`:

```typescript
// Change 30000 (30 seconds) to your desired interval
setInterval(() => {
  loadTransactions();
}, 30000); // milliseconds
```

## 📊 Production Build

To build for production:

```bash
npm run build
```

This creates optimized files in the `dist` folder. Deploy this folder to any static hosting service:
- Vercel
- Netlify
- GitHub Pages
- AWS S3 + CloudFront

## 🆘 Need Help?

Check the main README.md for detailed documentation or contact the development team.

---

**Happy Monitoring! 🔗✨**
