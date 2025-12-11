/**
 * Format large numbers with commas for better readability
 */
export const formatNumber = (num: number | bigint): string => {
  return num.toLocaleString();
};

/**
 * Format timestamp to readable date string
 */
export const formatDate = (timestamp: bigint | number): string => {
  const date = new Date(Number(timestamp) * 1000);
  return date.toLocaleString();
};

/**
 * Format amount from cents to LKR with 2 decimal places
 */
export const formatAmount = (amount: bigint | number): string => {
  return (Number(amount) / 100).toFixed(2);
};

/**
 * Truncate hash for display
 */
export const truncateHash = (hash: string, startChars: number = 8, endChars: number = 6): string => {
  if (hash.length <= startChars + endChars) return hash;
  return `${hash.substring(0, startChars)}...${hash.substring(hash.length - endChars)}`;
};

/**
 * Format address for display
 */
export const formatAddress = (address: string): string => {
  if (address === 'platform') return '🏢 Platform';
  if (address.startsWith('0x')) return truncateHash(address, 6, 4);
  return address;
};

/**
 * Get transaction type label
 */
export const getTransactionTypeLabel = (isPlatformFee: boolean): string => {
  return isPlatformFee ? 'Platform Fee' : 'Payment';
};

/**
 * Get transaction icon
 */
export const getTransactionIcon = (isPlatformFee: boolean): string => {
  return isPlatformFee ? '💰' : '💳';
};
