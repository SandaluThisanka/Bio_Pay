import React from 'react';

interface StatCardProps {
  label: string;
  value: string | number;
  icon?: string;
}

export const StatCard: React.FC<StatCardProps> = ({ label, value, icon }) => {
  return (
    <div className="glass-card stat-card">
      <div className="stat-label">
        {icon && `${icon} `}{label}
      </div>
      <div className="stat-value">{value}</div>
    </div>
  );
};
