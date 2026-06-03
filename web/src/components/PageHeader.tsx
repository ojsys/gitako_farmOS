import type { ReactNode } from 'react';

export function PageHeader({
  title,
  eyebrow,
  action,
}: {
  title: string;
  eyebrow?: string;
  action?: ReactNode;
}) {
  return (
    <div
      style={{
        display: 'flex',
        alignItems: 'flex-end',
        justifyContent: 'space-between',
        marginBottom: 'var(--space-xl)',
      }}
    >
      <div>
        {eyebrow && (
          <div
            style={{
              color: 'var(--color-text-secondary)',
              fontSize: 12,
              letterSpacing: 0.4,
              textTransform: 'uppercase',
            }}
          >
            {eyebrow}
          </div>
        )}
        <h1 style={{ margin: '4px 0 0', fontSize: 28, fontWeight: 600 }}>{title}</h1>
      </div>
      {action}
    </div>
  );
}
