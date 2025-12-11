import React from 'react';
import type { Transaction } from '../services/blockchain';

interface TransactionCardProps {
  transaction: Transaction;
}

export const TransactionCard: React.FC<TransactionCardProps> = ({ transaction }) => {
  const date = new Date(Number(transaction.timestamp) * 1000);
  const amountLKR = (Number(transaction.amount) / 100).toFixed(2);
  const cardClass = transaction.isPlatformFee ? 'transaction-card platform-fee' : 'transaction-card';

  return (
    <div className={cardClass}>
      <div className="tx-header">
        <div className="tx-id">
          <span className="tx-icon" aria-hidden="true">
            {transaction.isPlatformFee ? (
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-label="Platform fee">
                <circle cx="12" cy="12" r="9" stroke="currentColor" strokeWidth="1.5" />
                <circle cx="12" cy="12" r="4" fill="currentColor" />
              </svg>
            ) : (
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-label="Transaction">
                <rect x="2" y="5" width="20" height="14" rx="2" stroke="currentColor" strokeWidth="1.5" />
                <rect x="3.5" y="8.5" width="6" height="2" rx="0.5" fill="currentColor" />
              </svg>
            )}
          </span>
          <span className="tx-id-text">{transaction.txIdOffchain}</span>
        </div>
        <div className="tx-amount">LKR {amountLKR}</div>
      </div>
      <div className="tx-details">
        <div className="tx-detail">
          <span className="tx-detail-label">From</span>
          <span className="tx-detail-value">{transaction.fromId}</span>
        </div>
        <div className="tx-detail">
          <span className="tx-detail-label">To</span>
          <span className="tx-detail-value">{transaction.toId}</span>
        </div>
        <div className="tx-detail">
          <span className="tx-detail-label">Timestamp</span>
          <span className="tx-detail-value">{date.toLocaleString()}</span>
        </div>
        <div className="tx-detail">
          <span className="tx-detail-label">Data Hash</span>
          <span className="tx-detail-value hash-display">
            {transaction.dataHash.substring(0, 16)}...
          </span>
        </div>
      </div>
    </div>
  );
};
