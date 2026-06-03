import { useInventoryItems, useInventorySummary, useStores } from '../../api/hooks';
import type { InventoryItem } from '../../api/types';
import { Card, CardHeader } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { KpiCard } from '../../components/KpiCard';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge } from '../../components/StatusBadge';
import { formatNairaCompact, formatNumber, titleCase } from '../../shared/format';

export function InventoryPage() {
  const summary = useInventorySummary();
  const items = useInventoryItems();
  const stores = useStores();

  const columns: Column<InventoryItem>[] = [
    { key: 'name', header: 'Item', render: (i) => <span style={{ fontWeight: 600 }}>{i.name}</span> },
    { key: 'category', header: 'Category', render: (i) => titleCase(i.category || '—') },
    { key: 'on_hand', header: 'On hand', align: 'right', render: (i) => `${formatNumber(i.on_hand)} ${i.unit}` },
    { key: 'reorder', header: 'Reorder at', align: 'right', render: (i) => formatNumber(i.reorder_level) },
    { key: 'value', header: 'Value', align: 'right', render: (i) => formatNairaCompact(i.value_kobo) },
    {
      key: 'status',
      header: 'Status',
      render: (i) =>
        i.is_low_stock ? <StatusBadge label="Low stock" tone="danger" /> : <StatusBadge label="OK" tone="success" />,
    },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader eyebrow="Stores" title="Inventory" />

      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(4, 1fr)',
          gap: 'var(--space-lg)',
          marginBottom: 'var(--space-xl)',
        }}
      >
        <KpiCard label="Stores" value={summary.data?.store_count ?? stores.data?.length ?? '—'} />
        <KpiCard label="Items tracked" value={summary.data?.item_count ?? '—'} />
        <KpiCard label="Stock value" value={summary.data ? formatNairaCompact(summary.data.total_value_kobo) : '—'} />
        <KpiCard
          label="Low stock"
          value={summary.data?.low_stock_count ?? '—'}
          tone={summary.data && summary.data.low_stock_count > 0 ? 'negative' : 'default'}
          hint="below reorder level"
        />
      </div>

      <QueryBoundary isLoading={items.isLoading} isError={items.isError}>
        <Card padding="lg">
          <CardHeader title="Items" subtitle="Stock-on-hand · weighted-average value" />
          <DataTable
            columns={columns}
            rows={items.data ?? []}
            rowKey={(i) => i.id}
            emptyMessage="No inventory items yet. Add them from the mobile app."
          />
        </Card>
      </QueryBoundary>
    </div>
  );
}
