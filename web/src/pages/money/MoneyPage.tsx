import { useAccounts, useCashPosition, usePnl, useTransactions } from '../../api/hooks';
import type { Account, Transaction } from '../../api/types';
import { Card, CardHeader } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { KpiCard } from '../../components/KpiCard';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge } from '../../components/StatusBadge';
import { toCsv, downloadCsv } from '../../shared/csv';
import { formatDate, formatNaira, formatNairaCompact, titleCase } from '../../shared/format';

const KIND_TONE = { income: 'success', expense: 'danger', transfer: 'neutral' } as const;

export function MoneyPage() {
  const cash = useCashPosition();
  const pnl = usePnl();
  const accounts = useAccounts();
  const transactions = useTransactions();

  function exportCsv() {
    const rows = (transactions.data ?? []).map((t) => [
      t.posted_at,
      t.kind,
      t.account_name ?? '',
      t.enterprise_name ?? '',
      t.party_name ?? '',
      (t.amount_kobo / 100).toFixed(2),
      t.description ?? '',
    ]);
    const csv = toCsv(
      ['Posted at', 'Kind', 'Account', 'Enterprise', 'Party', 'Amount (NGN)', 'Description'],
      rows,
    );
    downloadCsv(`gitako-transactions-${new Date().toISOString().slice(0, 10)}.csv`, csv);
  }

  const accountColumns: Column<Account>[] = [
    { key: 'name', header: 'Account', render: (a) => <span style={{ fontWeight: 600 }}>{a.name}</span> },
    { key: 'type', header: 'Type', render: (a) => titleCase(a.type) },
    { key: 'balance', header: 'Balance', align: 'right', render: (a) => formatNaira(a.balance_kobo) },
  ];

  const txnColumns: Column<Transaction>[] = [
    { key: 'date', header: 'Date', render: (t) => formatDate(t.posted_at) },
    { key: 'kind', header: 'Kind', render: (t) => <StatusBadge label={titleCase(t.kind)} tone={KIND_TONE[t.kind]} /> },
    { key: 'account', header: 'Account', render: (t) => t.account_name ?? '—' },
    { key: 'enterprise', header: 'Enterprise', render: (t) => t.enterprise_name ?? '—' },
    {
      key: 'amount',
      header: 'Amount',
      align: 'right',
      render: (t) => (
        <span style={{ color: t.amount_kobo < 0 ? 'var(--color-danger)' : 'var(--color-success)', fontWeight: 600 }}>
          {formatNaira(t.amount_kobo)}
        </span>
      ),
    },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader
        eyebrow="Bookkeeping"
        title="Money"
        action={
          <button
            onClick={exportCsv}
            disabled={!transactions.data?.length}
            style={{
              padding: '8px 14px',
              borderRadius: 'var(--radius-md)',
              border: '1px solid var(--color-border)',
              background: 'var(--color-surface)',
              cursor: transactions.data?.length ? 'pointer' : 'not-allowed',
              fontSize: 13,
              fontWeight: 600,
            }}
          >
            Export CSV
          </button>
        }
      />

      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(4, 1fr)',
          gap: 'var(--space-lg)',
          marginBottom: 'var(--space-xl)',
        }}
      >
        <KpiCard label="Cash position" value={cash.data ? formatNairaCompact(cash.data.total_kobo) : '—'} />
        <KpiCard label="Money in" value={pnl.data ? formatNairaCompact(pnl.data.money_in_kobo) : '—'} tone="positive" />
        <KpiCard label="Money out" value={pnl.data ? formatNairaCompact(pnl.data.money_out_kobo) : '—'} tone="negative" />
        <KpiCard
          label="Net"
          value={pnl.data ? formatNairaCompact(pnl.data.net_kobo) : '—'}
          tone={pnl.data && pnl.data.net_kobo < 0 ? 'negative' : 'positive'}
        />
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: 'var(--space-lg)' }}>
        <QueryBoundary isLoading={accounts.isLoading} isError={accounts.isError}>
          <Card padding="lg">
            <CardHeader title="Accounts" />
            <DataTable columns={accountColumns} rows={accounts.data ?? []} rowKey={(a) => a.id} emptyMessage="No accounts yet." />
          </Card>
        </QueryBoundary>

        <QueryBoundary isLoading={transactions.isLoading} isError={transactions.isError}>
          <Card padding="lg">
            <CardHeader title="Transactions" subtitle="Most recent first" />
            <DataTable columns={txnColumns} rows={transactions.data ?? []} rowKey={(t) => t.id} emptyMessage="No transactions yet." />
          </Card>
        </QueryBoundary>
      </div>
    </div>
  );
}
