import type { ReactNode } from 'react';

/** Uniform loading / error states for React Query-backed views. */
export function QueryBoundary({
  isLoading,
  isError,
  children,
  loadingLabel = 'Loading…',
}: {
  isLoading: boolean;
  isError: boolean;
  children: ReactNode;
  loadingLabel?: string;
}) {
  if (isLoading) {
    return <div style={{ padding: 'var(--space-xl)', color: 'var(--color-text-secondary)' }}>{loadingLabel}</div>;
  }
  if (isError) {
    return (
      <div style={{ padding: 'var(--space-xl)', color: 'var(--color-danger)' }}>
        Couldn’t load this data. Check your connection and try again.
      </div>
    );
  }
  return <>{children}</>;
}
