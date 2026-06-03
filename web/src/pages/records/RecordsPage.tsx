import { useState } from 'react';

import { useActivities, useEnterprises } from '../../api/hooks';
import type { Activity } from '../../api/types';
import { Card } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { formatDate, formatNairaCompact, titleCase } from '../../shared/format';

export function RecordsPage() {
  const [enterprise, setEnterprise] = useState<string>('');
  const enterprises = useEnterprises();
  const { data, isLoading, isError } = useActivities(enterprise ? { enterprise } : undefined);

  const entName = new Map((enterprises.data ?? []).map((e) => [e.id, e.name]));

  const columns: Column<Activity>[] = [
    { key: 'type', header: 'Activity', render: (a) => <span style={{ fontWeight: 600 }}>{titleCase(a.type)}</span> },
    { key: 'enterprise', header: 'Enterprise', render: (a) => (a.enterprise ? entName.get(a.enterprise) ?? '—' : '—') },
    { key: 'when', header: 'When', render: (a) => formatDate(a.occurred_at) },
    { key: 'by', header: 'By', render: (a) => a.performed_by_label ?? a.actor_user_phone ?? '—' },
    { key: 'cost', header: 'Cost', align: 'right', render: (a) => formatNairaCompact(a.cost_kobo) },
    {
      key: 'notes',
      header: 'Notes',
      render: (a) => (
        <span style={{ color: 'var(--color-text-secondary)' }}>{a.notes ? a.notes.slice(0, 60) : '—'}</span>
      ),
    },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader
        eyebrow="History"
        title="Records"
        action={
          <select
            value={enterprise}
            onChange={(e) => setEnterprise(e.target.value)}
            aria-label="Filter by enterprise"
            style={{
              padding: '6px 10px',
              borderRadius: 'var(--radius-md)',
              border: '1px solid var(--color-border)',
              background: 'var(--color-surface)',
              fontSize: 13,
            }}
          >
            <option value="">All enterprises</option>
            {(enterprises.data ?? []).map((e) => (
              <option key={e.id} value={e.id}>
                {e.name}
              </option>
            ))}
          </select>
        }
      />
      <QueryBoundary isLoading={isLoading} isError={isError}>
        <Card padding="lg">
          <DataTable
            columns={columns}
            rows={data ?? []}
            rowKey={(a) => a.id}
            emptyMessage="No activity records yet."
          />
        </Card>
      </QueryBoundary>
    </div>
  );
}
