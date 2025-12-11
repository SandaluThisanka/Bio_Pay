# 🔗 BioPay Blockchain Audit Dashboard

A **cyberpunk-themed** blockchain transaction viewer with real-time monitoring capabilities.

## 🎨 Features

- 🟣 **Neon Cyberpunk Design** - Futuristic UI with glowing effects and glass morphism
- 🔗 **Blockchain Integration** - Connect to any Ethereum-compatible network
- 📊 **Real-time Stats** - Monitor total transactions, current block, and network status
- 💳 **Transaction History** - View detailed transaction records with filtering
- 🔍 **Search & Filter** - Find specific transactions by ID or type
- ⚡ **Auto-refresh** - Automatic updates every 30 seconds

## 🚀 Setup Instructions

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment Variables

Create a `.env` file in the root directory:

```env
VITE_RPC_URL=https://sepolia.infura.io/v3/YOUR_PROJECT_ID
VITE_CONTRACT_ADDRESS=0xYourContractAddress
```

**Important:** Replace with your actual values:
- `VITE_RPC_URL`: Your blockchain RPC endpoint (Infura, Alchemy, etc.)
- `VITE_CONTRACT_ADDRESS`: Your deployed BioPay smart contract address

### 3. Run Development Server

```bash
npm run dev
```

The dashboard will be available at `http://localhost:5173`

### 4. Build for Production

```bash
npm run build
```

## 🎯 Usage

1. **Enter Blockchain Credentials**
   - Input your RPC URL
   - Input your Contract Address
   - Click "Connect to Blockchain"

2. **View Statistics**
   - Total Transactions count
   - Current Block number
   - Network name

3. **Browse Transactions**
   - View all transactions with details
   - Filter by type (All, Payments, Platform Fees)
   - Search by Transaction ID
   - Auto-refreshes every 30 seconds

## 🎨 Design Theme

### Color Palette
- **Background:** `#0A0F1F` (Deep void)
- **Primary Neon:** `#00E5FF` (Cyan)
- **Accent Neon:** `#7C4DFF` (Violet)
- **Alert:** `#FF008C` (Pink)
- **Success:** `#00FF7F` (Green)
- **Glass Background:** `#091931`
- **Border Glow:** `#1F3559`

### Typography
- **Headers:** Orbitron (Futuristic)
- **Body:** Rajdhani (Clean & Modern)
- **Code:** Courier New (Monospace)

## 🔧 Technology Stack

- **React** + **TypeScript** - Frontend framework
- **Vite** - Build tool
- **Ethers.js** - Blockchain integration
- **CSS3** - Cyberpunk styling with animations

## 📊 Transaction Data

Each transaction displays:
- Transaction ID (offchain)
- Amount (in LKR)
- From/To addresses
- Timestamp
- Data hash
- Platform fee indicator

## 🔐 Security Notes

- Never commit `.env` file to version control
- Keep your RPC URL and private keys secure
- Use environment variables for sensitive data
- Regularly update dependencies

## 📝 Contract ABI

The dashboard uses the following contract functions:
- `getTotalTransactions()` - Get total transaction count
- `getTransactionIdByIndex(uint256)` - Get transaction ID by index
- `getTransaction(string)` - Get full transaction details

## 🎯 Future Enhancements

- [ ] Real-time event listening
- [ ] Transaction export (CSV/JSON)
- [ ] Advanced analytics charts
- [ ] Multi-network support
- [ ] Mobile responsive optimizations
- [ ] Dark/Light theme toggle

## 📄 License

MIT License - Feel free to use and modify

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

**Built with 💜 for BioPay System**
