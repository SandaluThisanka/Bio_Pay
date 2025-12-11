# 📁 Project Structure

```
blockchain_dashboard/
├── 📄 .env                          # Environment variables (RPC URL, Contract Address)
├── 📄 .env.example                  # Example environment file
├── 📄 .gitignore                    # Git ignore rules
├── 📄 package.json                  # NPM dependencies
├── 📄 README.md                     # Main documentation
├── 📄 QUICK_START.md               # Quick setup guide
├── 📄 index.html                    # HTML entry point with Google Fonts
├── 📄 vite.config.ts               # Vite configuration
├── 📄 tsconfig.json                # TypeScript configuration
│
├── 📁 public/                       # Static assets
│   └── vite.svg
│
└── 📁 src/                          # Source code
    ├── 📄 main.tsx                  # React entry point
    ├── 📄 App.tsx                   # Main dashboard component
    ├── 📄 App.css                   # Component styles
    ├── 📄 index.css                 # Global styles & theme
    │
    ├── 📁 components/               # React components
    │   ├── TransactionCard.tsx      # Transaction display card
    │   └── StatCard.tsx             # Statistics card
    │
    ├── 📁 services/                 # Business logic
    │   └── blockchain.ts            # Blockchain service (ethers.js wrapper)
    │
    └── 📁 utils/                    # Helper functions
        └── formatters.ts            # Data formatting utilities
```

## 📝 File Descriptions

### Root Configuration Files

#### `.env`
Environment variables for blockchain connection:
- `VITE_RPC_URL` - Blockchain RPC endpoint
- `VITE_CONTRACT_ADDRESS` - Smart contract address

#### `package.json`
NPM dependencies:
- `react` - UI framework
- `ethers` - Blockchain interaction library
- `vite` - Build tool

### Source Files

#### `src/main.tsx`
- React entry point
- Renders root App component
- Includes StrictMode wrapper

#### `src/App.tsx` (Main Component)
**State Management:**
- RPC URL and contract address
- Connection status
- Statistics (total transactions, block number, network)
- Transaction list
- Filters (type, search term)

**Features:**
- Connect to blockchain
- Load and display transactions
- Filter transactions by type
- Search transactions by ID
- Auto-refresh every 30 seconds

#### `src/App.css`
Component-specific styles:
- Glass morphism cards
- Neon buttons
- Transaction cards
- Filters
- Animations

#### `src/index.css`
Global styles:
- CSS variables for colors
- Cyberpunk theme
- Animated background grid
- Scrollbar styling
- Typography

### Components

#### `components/TransactionCard.tsx`
Displays individual transaction with:
- Transaction ID
- Amount in LKR
- From/To addresses
- Timestamp
- Data hash
- Visual distinction for platform fees

**Props:**
```typescript
interface TransactionCardProps {
  transaction: Transaction;
}
```

#### `components/StatCard.tsx`
Displays statistics with:
- Icon (optional)
- Label
- Value
- Glass morphism styling

**Props:**
```typescript
interface StatCardProps {
  label: string;
  value: string | number;
  icon?: string;
}
```

### Services

#### `services/blockchain.ts`
**BlockchainService Class:**

Methods:
- `connect(rpcUrl, contractAddress)` - Connect to blockchain
- `loadTransactions()` - Fetch all transactions
- `getStats()` - Get current statistics
- `isConnected()` - Check connection status

**Interfaces:**
```typescript
interface Transaction {
  txIdOffchain: string;
  dataHash: string;
  amount: bigint;
  timestamp: bigint;
  fromId: string;
  toId: string;
  isPlatformFee: boolean;
}

interface BlockchainStats {
  totalTransactions: number;
  currentBlock: number;
  networkName: string;
}
```

**Contract ABI:**
- `getTotalTransactions()`
- `getTransactionIdByIndex(uint256)`
- `getTransaction(string)`

### Utils

#### `utils/formatters.ts`
Helper functions:
- `formatNumber(num)` - Add commas to numbers
- `formatDate(timestamp)` - Convert timestamp to readable date
- `formatAmount(amount)` - Format amount in LKR
- `truncateHash(hash)` - Shorten hash for display
- `formatAddress(address)` - Format blockchain address
- `getTransactionTypeLabel(isPlatformFee)` - Get type label
- `getTransactionIcon(isPlatformFee)` - Get emoji icon

## 🎨 Styling Architecture

### CSS Variables (index.css)
```css
--bg-void: #0A0F1F        /* Background */
--neon-cyan: #00E5FF      /* Primary */
--neon-violet: #7C4DFF    /* Accent */
--neon-pink: #FF008C      /* Error */
--neon-green: #00FF7F     /* Success */
--glass-bg: #091931       /* Card background */
--border-glow: #1F3559    /* Borders */
```

### Animation System
1. **Grid Animation** - Moving background grid
2. **Pulse Animation** - Glowing orb effect
3. **Glitch Animation** - Title glitch effect
4. **Scan Animation** - Card scanning line
5. **Fade Animations** - Element entrance effects
6. **Hover Effects** - Card and button interactions

### Typography
- **Headers:** Orbitron (futuristic, bold)
- **Body:** Rajdhani (modern, readable)
- **Code/Hash:** Courier New (monospace)

## 🔄 Data Flow

```
User Input (RPC URL, Contract Address)
    ↓
App.tsx (connectToBlockchain)
    ↓
BlockchainService.connect()
    ↓
ethers.js (Provider + Contract)
    ↓
Smart Contract on Blockchain
    ↓
BlockchainService.loadTransactions()
    ↓
Transaction[] data
    ↓
App.tsx (state update)
    ↓
TransactionCard components (render)
```

## 🔌 Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `VITE_RPC_URL` | Blockchain RPC endpoint | `https://sepolia.infura.io/v3/abc123` |
| `VITE_CONTRACT_ADDRESS` | Smart contract address | `0x1234...5678` |

**Note:** Vite requires `VITE_` prefix for client-side environment variables.

## 🚀 Build Process

### Development
```bash
npm run dev
```
- Starts Vite dev server
- Hot module replacement (HMR)
- Available at http://localhost:5173

### Production
```bash
npm run build
```
- TypeScript compilation check
- Bundle optimization
- Output to `dist/` folder
- Ready for deployment

## 📦 Dependencies

### Runtime
- `react@18.3.1` - UI framework
- `react-dom@18.3.1` - React DOM rendering
- `ethers@6.13.5` - Blockchain interaction

### Development
- `@vitejs/plugin-react@4.3.4` - React plugin for Vite
- `typescript@5.6.2` - TypeScript compiler
- `vite@6.0.6` - Build tool

## 🔐 Security Considerations

1. **Environment Variables**
   - Never commit `.env` to git
   - Use `.env.example` for templates
   - Keep RPC URLs and API keys private

2. **Contract Interactions**
   - Read-only operations (no transactions)
   - No private keys required
   - No wallet connection needed

3. **Data Validation**
   - Type safety with TypeScript
   - Error handling for all async operations
   - Input validation for RPC URL and contract address

## 🎯 Performance

- **Lazy Loading** - Components loaded on demand
- **Auto-refresh** - 30-second intervals (configurable)
- **Optimized Rendering** - React key props for list items
- **Caching** - Vite caching for faster builds

---

**Last Updated:** November 2025
