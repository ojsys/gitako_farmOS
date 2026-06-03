export type BadgeTone = 'success' | 'warning' | 'danger' | 'neutral' | 'info';

const TONE_STYLES: Record<BadgeTone, { bg: string; fg: string }> = {
  success: { bg: 'var(--color-brand-soft)', fg: 'var(--color-success)' },
  warning: { bg: '#FBF0DC', fg: 'var(--color-warning)' },
  danger: { bg: '#F7E2DE', fg: 'var(--color-danger)' },
  neutral: { bg: 'var(--color-surface-muted)', fg: 'var(--color-text-secondary)' },
  info: { bg: '#E4EEF6', fg: '#2B6CB0' },
};

export function StatusBadge({ label, tone = 'neutral' }: { label: string; tone?: BadgeTone }) {
  const { bg, fg } = TONE_STYLES[tone];
  return (
    <span
      style={{
        display: 'inline-block',
        padding: '2px 10px',
        borderRadius: 999,
        background: bg,
        color: fg,
        fontSize: 12,
        fontWeight: 600,
        whiteSpace: 'nowrap',
      }}
    >
      {label}
    </span>
  );
}
