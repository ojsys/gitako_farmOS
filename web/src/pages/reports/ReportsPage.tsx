/**
 * Reports — charts over the current farm's finance + production data.
 * Yield/FCR time-series will land once a per-enterprise time-series endpoint
 * exists; for now we chart what the aggregate endpoints expose:
 * expense breakdown, cash position, and net margin per enterprise.
 */
import { useCashPosition, useCreditScore, usePnl } from '../../api/hooks';
import { Card, CardHeader } from '../../components/Card';
import { DonutChart, MoneyBarChart, type NamedValue } from '../../components/charts/Charts';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge, type BadgeTone } from '../../components/StatusBadge';
import { titleCase } from '../../shared/format';

const BAND_TONE: Record<string, BadgeTone> = {
  excellent: 'success',
  good: 'success',
  fair: 'warning',
  building: 'neutral',
};

export function ReportsPage() {
  const pnl = usePnl();
  const cash = useCashPosition();
  const score = useCreditScore();

  const expenseBreakdown: NamedValue[] = (pnl.data?.by_enterprise ?? [])
    .filter((e) => e.out_kobo > 0)
    .map((e) => ({ name: e.name, value: e.out_kobo }));

  const cashByAccount: NamedValue[] = (cash.data?.by_account ?? []).map((a) => ({
    name: `${a.name} (${titleCase(a.type)})`,
    value: a.balance_kobo,
  }));

  const marginByEnterprise: NamedValue[] = (pnl.data?.by_enterprise ?? []).map((e) => ({
    name: e.name,
    value: e.net_kobo,
  }));

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader eyebrow="Analytics" title="Reports" />

      {score.data && (
        <Card padding="lg" style={{ marginBottom: 'var(--space-lg)' }}>
          <CardHeader title="Farm credit score" subtitle="Your operational track record · share with partners" />
          <div style={{ display: 'flex', alignItems: 'baseline', gap: 'var(--space-md)' }}>
            <div style={{ fontSize: 40, fontWeight: 700, color: 'var(--color-brand-deep)' }}>{score.data.score}</div>
            <div style={{ color: 'var(--color-text-secondary)' }}>/ {score.data.max_score}</div>
            <StatusBadge label={titleCase(score.data.band)} tone={BAND_TONE[score.data.band] ?? 'neutral'} />
          </div>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 'var(--space-lg)', marginTop: 'var(--space-md)' }}>
            {Object.entries(score.data.components).map(([key, c]) => (
              <div key={key} style={{ fontSize: 12 }}>
                <div style={{ color: 'var(--color-text-secondary)' }}>{titleCase(key)}</div>
                <div style={{ fontWeight: 600, fontSize: 16 }}>{c.score}<span style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>/100</span></div>
              </div>
            ))}
          </div>
        </Card>
      )}

      <QueryBoundary isLoading={pnl.isLoading || cash.isLoading} isError={pnl.isError || cash.isError}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 'var(--space-lg)' }}>
          <Card padding="lg">
            <CardHeader title="Expense breakdown" subtitle="By enterprise" />
            <DonutChart data={expenseBreakdown} emptyMessage="No expenses recorded yet." />
          </Card>

          <Card padding="lg">
            <CardHeader title="Cash position" subtitle="By account" />
            <MoneyBarChart data={cashByAccount} emptyMessage="No accounts yet." />
          </Card>

          <Card padding="lg" style={{ gridColumn: '1 / -1' }}>
            <CardHeader title="Net margin" subtitle="Per enterprise · income − expense" />
            <MoneyBarChart data={marginByEnterprise} emptyMessage="No enterprise finance data yet." />
          </Card>
        </div>
      </QueryBoundary>
    </div>
  );
}
