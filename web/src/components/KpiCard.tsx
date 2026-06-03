import type { ReactNode } from 'react';

import { Card } from './Card';

export function KpiCard({
  label,
  value,
  hint,
  tone = 'default',
}: {
  label: string;
  value: ReactNode;
  hint?: ReactNode;
  tone?: 'default' | 'positive' | 'negative';
}) {
  const valueColor =
    tone === 'positive' ? 'var(--color-success)' : tone === 'negative' ? 'var(--color-danger)' : 'var(--color-text)';
  return (
    <Card padding="lg">
      <div style={{ color: 'var(--color-text-secondary)', fontSize: 12, textTransform: 'uppercase', letterSpacing: 0.6 }}>
        {label}
      </div>
      <div style={{ fontSize: 26, fontWeight: 600, margin: '6px 0 4px', color: valueColor }}>{value}</div>
      {hint != null && <div style={{ color: 'var(--color-text-secondary)', fontSize: 12 }}>{hint}</div>}
    </Card>
  );
}
