import type { CSSProperties, ReactNode } from 'react';

export function Card({
  children,
  padding = 'lg',
  style,
}: {
  children: ReactNode;
  padding?: 'none' | 'md' | 'lg';
  style?: CSSProperties;
}) {
  return (
    <div
      style={{
        background: 'var(--color-surface)',
        border: '1px solid var(--color-border)',
        borderRadius: 'var(--radius-lg)',
        padding: padding === 'none' ? 0 : `var(--space-${padding})`,
        ...style,
      }}
    >
      {children}
    </div>
  );
}

export function CardHeader({
  title,
  subtitle,
  action,
}: {
  title: string;
  subtitle?: string;
  action?: ReactNode;
}) {
  return (
    <div
      style={{
        display: 'flex',
        alignItems: 'flex-start',
        justifyContent: 'space-between',
        marginBottom: 'var(--space-lg)',
      }}
    >
      <div>
        <h2 style={{ margin: 0, fontSize: 16, fontWeight: 600 }}>{title}</h2>
        {subtitle && (
          <div style={{ color: 'var(--color-text-secondary)', fontSize: 12, marginTop: 2 }}>{subtitle}</div>
        )}
      </div>
      {action}
    </div>
  );
}
