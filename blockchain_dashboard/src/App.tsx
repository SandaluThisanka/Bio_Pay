import { useState, useEffect } from 'react';
import './App.css';
import { blockchainService } from './services/blockchain';
import type { Transaction, BlockchainStats } from './services/blockchain';
import { TransactionCard } from './components/TransactionCard';
import { StatCard } from './components/StatCard';
import FloatingLines from './components/backgrounds/FloatingLines';
import { getEnv } from "./config/env";

const { RPC_URL, CONTRACT_ADDRESS } = getEnv();

type MessageType = 'loading' | 'error' | 'success' | null;

function App() {
  const rpcUrl = RPC_URL || '';
  const contractAddress = CONTRACT_ADDRESS || '';
  const [message, setMessage] = useState<{ text: string; type: MessageType }>({ text: '', type: null });
  const [stats, setStats] = useState<BlockchainStats | null>(null);
  const [transactions, setTransactions] = useState<Transaction[]>([]);
  const [filteredTransactions, setFilteredTransactions] = useState<Transaction[]>([]);
  const [filterType, setFilterType] = useState<'all' | 'payment' | 'fee'>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [isConnected, setIsConnected] = useState(false);
  const [isLoading, setIsLoading] = useState(false);

  const showMessage = (text: string, type: MessageType) => {
    setMessage({ text, type });
    if (type === 'success') {
      setTimeout(() => setMessage({ text: '', type: null }), 5000);
    }
  };

  const connectToBlockchain = async () => {
    if (!rpcUrl || !contractAddress) {
      showMessage('Please provide both RPC URL and Contract Address', 'error');
      return;
    }

    try {
      showMessage('Connecting to blockchain...', 'loading');
      const blockchainStats = await blockchainService.connect(rpcUrl, contractAddress);
      setStats(blockchainStats);
      setIsConnected(true);
      showMessage('Successfully connected to blockchain!', 'success');
      await loadTransactions();
    } catch (error) {
      console.error('Connection error:', error);
      showMessage(`❌ Failed to connect: ${error instanceof Error ? error.message : 'Unknown error'}`, 'error');
      setIsConnected(false);
    }
  };

  const loadTransactions = async () => {
    if (!blockchainService.isConnected()) {
      showMessage('Please connect to blockchain first', 'error');
      return;
    }

    try {
      setIsLoading(true);
      const txList = await blockchainService.loadTransactions();
      setTransactions(txList);
      setFilteredTransactions(txList);
      
      // Update stats
      const updatedStats = await blockchainService.getStats();
      if (updatedStats) {
        setStats(updatedStats);
      }
    } catch (error) {
      console.error('Error loading transactions:', error);
      showMessage(`Failed to load transactions: ${error instanceof Error ? error.message : 'Unknown error'}`, 'error');
    } finally {
      setIsLoading(false);
    }
  };

  const filterTransactions = () => {
    let filtered = transactions;

    // Filter by type
    if (filterType === 'payment') {
      filtered = filtered.filter(tx => !tx.isPlatformFee);
    } else if (filterType === 'fee') {
      filtered = filtered.filter(tx => tx.isPlatformFee);
    }

    // Filter by search term
    if (searchTerm) {
      filtered = filtered.filter(tx =>
        tx.txIdOffchain.toLowerCase().includes(searchTerm.toLowerCase())
      );
    }

    setFilteredTransactions(filtered);
  };

  useEffect(() => {
    filterTransactions();
  }, [filterType, searchTerm, transactions]);

  // Auto-connect on mount
  useEffect(() => {
    connectToBlockchain();
  }, []);

  return (
    <div className="dashboard">
      <div className="background-hero">
        <FloatingLines
          enabledWaves={['top', 'middle', 'bottom']}
          lineCount={[10, 15, 20]}
          lineDistance={[8, 6, 4]}
          bendRadius={5.0}
          bendStrength={-0.5}
          interactive={true}
          parallax={true}
          mixBlendMode={'screen'}
        />
      </div>

      <div className="dashboard-content">
      {/* Header */}
      <div className="header">
        <h1>FaceWallet Blockchain Audit</h1>
        <p className="subtitle">Transparent & Immutable Transaction Ledger</p>
      </div>

      {/* Configuration Section */}
      <div className="glass-card config-section">
        <h2>Blockchain Configuration</h2>
        <div className="config-info">
          <div className="config-item">
            <span className="config-label">RPC URL:</span>
            <span className="config-value">{rpcUrl || 'Not configured'}</span>
          </div>
          <div className="config-item">
            <span className="config-label">Contract Address:</span>
            <span className="config-value">{contractAddress || 'Not configured'}</span>
          </div>
        </div>
      </div>

      {/* Connection Status */}
      {message.text && message.type && (
        <div className={`message ${message.type}`}>
          {message.text}
        </div>
      )}

      {/* Statistics */}
      {isConnected && stats && (
        <div className="stats-grid">
          <StatCard
            icon=""
            label="Total Transactions"
            value={stats.totalTransactions.toLocaleString()}
          />
          <StatCard
            icon=""
            label="Current Block"
            value={stats.currentBlock.toLocaleString()}
          />
          <StatCard
            icon=""
            label="Network"
            value={stats.networkName}
          />
        </div>
      )}

      {/* Transactions Section */}
      {isConnected && (
        <div className="glass-card transactions-section">
          <h2>Transaction History</h2>

          <div className="filters">
            <div className="form-group">
              <label htmlFor="filterType">Filter by Type</label>
              <select
                id="filterType"
                value={filterType}
                onChange={(e) => setFilterType(e.target.value as 'all' | 'payment' | 'fee')}
              >
                <option value="all">All Transactions</option>
                <option value="payment">Payments Only</option>
                <option value="fee">Platform Fees Only</option>
              </select>
            </div>
            <div className="form-group">
              <label htmlFor="searchTx">Search Transaction ID</label>
              <input
                type="text"
                id="searchTx"
                placeholder="Search..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
            </div>
          </div>

          <button className="neon-button" onClick={loadTransactions} disabled={isLoading}>
            Refresh Transactions
          </button>

          <div style={{ marginTop: '1.5rem' }}>
            {isLoading ? (
              <div className="loading-state">Loading transactions...</div>
            ) : filteredTransactions.length === 0 ? (
              <div className="empty-state">
                {transactions.length === 0
                  ? 'No transactions found'
                  : 'No transactions match your filters'}
              </div>
            ) : (
              filteredTransactions.map((tx) => (
                <TransactionCard key={tx.txIdOffchain} transaction={tx} />
              ))
            )}
          </div>
        </div>
      )}
      </div>
    </div>
  );
}

export default App;

