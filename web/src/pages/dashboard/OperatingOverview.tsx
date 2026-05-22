/**
 * Operating overview dashboard.
 *
 * Stub of /screens_download/webdashboard/Commercial _ operating overview.png.
 * KPI cards across the top, enterprise table in the middle, approval queue
 * on the right. Real data wiring comes with the enterprises/finance feature work.
 */
export function OperatingOverview() {
  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <div style={{ display: 'flex', alignItems: 'baseline', gap: 'var(--space-md)' }}>
        <div style={{ color: 'var(--color-text-secondary)', fontSize: 12, letterSpacing: 0.4, textTransform: 'uppercase' }}>
          Lekan Adesina Farms · 2026 wet season
        </div>
      </div>
      <h1 style={{ margin: '4px 0 var(--space-xl)', fontSize: 28, fontWeight: 600 }}>Operating overview</h1>

      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(4, 1fr)',
          gap: 'var(--space-lg)',
          marginBottom: 'var(--space-xl)',
        }}
      >
        <KpiCard label="Cash position" value="—" hint="connect a Money account" />
        <KpiCard label="Season profit · projected" value="—" hint="needs enterprise P&L" />
        <KpiCard label="Live enterprises" value="0" hint="add a crop or flock to start" />
        <KpiCard label="Activities this week" value="0" hint="0 late" />
      </div>

      <Card>
        <CardHeader title="Enterprises" subtitle="Plan vs. actual · current season" />
        <EmptyState message="No enterprises yet. Add one from the mobile app to populate this view." />
      </Card>
    </div>
  );
}

function KpiCard({ label, value, hint }: { label: string; value: string; hint: string }) {
  return (
    <Card padding="lg">
      <div style={{ color: 'var(--color-text-secondary)', fontSize: 12, textTransform: 'uppercase', letterSpacing: 0.6 }}>{label}</div>
      <div style={{ fontSize: 26, fontWeight: 600, margin: '6px 0 4px' }}>{value}</div>
      <div style={{ color: 'var(--color-text-secondary)', fontSize: 12 }}>{hint}</div>
    </Card>
  );
}

function Card({ children, padding = 'lg' }: { children: React.ReactNode; padding?: 'md' | 'lg' }) {
  return (
    <div
      style={{
        background: 'var(--color-surface)',
        border: '1px solid var(--color-border)',
        borderRadius: 'var(--radius-lg)',
        padding: `var(--space-${padding})`,
      }}
    >
      {children}
    </div>
  );
}

function CardHeader({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <div style={{ marginBottom: 'var(--space-md)' }}>
      <div style={{ fontSize: 16, fontWeight: 600 }}>{title}</div>
      {subtitle && <div style={{ color: 'var(--color-text-secondary)', fontSize: 13 }}>{subtitle}</div>}
    </div>
  );
}

function EmptyState({ message }: { message: string }) {
  return (
    <div style={{ color: 'var(--color-text-secondary)', padding: 'var(--space-xl) 0', textAlign: 'center' }}>
      {message}
    </div>
  );
}
