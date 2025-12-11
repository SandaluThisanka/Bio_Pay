import { ethers } from 'ethers';

const CONTRACT_ABI = [
  "function getTotalTransactions() public view returns (uint256)",
  "function getTransactionIdByIndex(uint256 index) public view returns (string)",
  "function getTransaction(string txIdOffchain) public view returns (tuple(string txIdOffchain, bytes32 dataHash, uint256 amount, uint256 timestamp, string fromId, string toId, bool exists))",
  "event TransactionRecorded(string indexed txIdOffchain, bytes32 dataHash, uint256 amount, uint256 timestamp, string fromId, string toId)"
];

export interface Transaction {
  txIdOffchain: string;
  dataHash: string;
  amount: bigint;
  timestamp: bigint;
  fromId: string;
  toId: string;
  isPlatformFee: boolean;
}

export interface BlockchainStats {
  totalTransactions: number;
  currentBlock: number;
  networkName: string;
}

export class BlockchainService {
  private provider: ethers.JsonRpcProvider | null = null;
  private contract: ethers.Contract | null = null;

  async connect(rpcUrl: string, contractAddress: string): Promise<BlockchainStats> {
    try {
      this.provider = new ethers.JsonRpcProvider(rpcUrl);
      this.contract = new ethers.Contract(contractAddress, CONTRACT_ABI, this.provider);

      const network = await this.provider.getNetwork();
      const blockNumber = await this.provider.getBlockNumber();
      const totalTx = await this.contract.getTotalTransactions();

      return {
        totalTransactions: Number(totalTx),
        currentBlock: blockNumber,
        networkName: network.name
      };
    } catch (error) {
      throw new Error(`Failed to connect to blockchain: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  async loadTransactions(): Promise<Transaction[]> {
    if (!this.contract) {
      throw new Error('Contract not initialized. Please connect first.');
    }

    const totalTx = await this.contract.getTotalTransactions();
    const txCount = Number(totalTx);

    if (txCount === 0) {
      return [];
    }

    const transactions: Transaction[] = [];

    for (let i = txCount - 1; i >= 0; i--) {
      const txId = await this.contract.getTransactionIdByIndex(i);
      const tx = await this.contract.getTransaction(txId);

      transactions.push({
        txIdOffchain: tx.txIdOffchain,
        dataHash: tx.dataHash,
        amount: tx.amount,
        timestamp: tx.timestamp,
        fromId: tx.fromId,
        toId: tx.toId,
        isPlatformFee: tx.toId === 'platform'
      });
    }

    return transactions;
  }

  async getStats(): Promise<BlockchainStats | null> {
    if (!this.provider || !this.contract) {
      return null;
    }

    try {
      const network = await this.provider.getNetwork();
      const blockNumber = await this.provider.getBlockNumber();
      const totalTx = await this.contract.getTotalTransactions();

      return {
        totalTransactions: Number(totalTx),
        currentBlock: blockNumber,
        networkName: network.name
      };
    } catch (error) {
      console.error('Failed to get stats:', error);
      return null;
    }
  }

  isConnected(): boolean {
    return this.contract !== null && this.provider !== null;
  }
}

export const blockchainService = new BlockchainService();
