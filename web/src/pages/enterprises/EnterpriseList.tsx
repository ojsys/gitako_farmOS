import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';

import { useCreateEnterprise, useDeleteEnterprise, useEnterprises } from '../../api/hooks';
import type { Enterprise, EnterpriseType, LifecycleState } from '../../api/types';
import { Card } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { Modal } from '../../components/Modal';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge } from '../../components/StatusBadge';
import { formatDate, titleCase } from '../../shared/format';
import { lifecycleTone } from '../../shared/health';

const TYPE_LABEL: Record<EnterpriseType, string> = {
  crop_cycle: 'Crop',
  flock: 'Poultry',
  herd: 'Livestock',
  pond: 'Fish',
  processing_line: 'Processing',
};

export function EnterpriseList() {
  const navigate = useNavigate();
  const { data, isLoading, isError } = useEnterprises();
  const createMutation = useCreateEnterprise();
  const deleteMutation = useDeleteEnterprise();

  const [stateFilter, setStateFilter] = useState<LifecycleState | 'all'>('all');
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [newName, setNewName] = useState('');
  const [newType, setNewType] = useState<EnterpriseType>('crop_cycle');

  const rows = useMemo(
    () => (data ?? []).filter((e) => stateFilter === 'all' || e.lifecycle_state === stateFilter),
    [data, stateFilter],
  );

  async function handleAdd(e: React.FormEvent) {
    e.preventDefault();
    if (!newName.trim()) return;
    try {
      await createMutation.mutateAsync({
        name: newName,
        type: newType,
        lifecycle_state: 'active',
        attrs: {},
      });
      setIsAddModalOpen(false);
      setNewName('');
    } catch (err) {
      console.error(err);
    }
  }

  async function handleDelete(id: string, e: React.MouseEvent) {
    e.stopPropagation();
    if (!window.confirm('Are you sure you want to delete this enterprise?')) return;
    try {
      await deleteMutation.mutateAsync(id);
    } catch (err) {
      console.error(err);
    }
  }

  const columns: Column<Enterprise>[] = [
    {
      key: 'name',
      header: 'Name',
      render: (e) => <span style={{ fontWeight: 600 }}>{e.name}</span>,
    },
    { key: 'type', header: 'Type', render: (e) => TYPE_LABEL[e.type] },
    {
      key: 'detail',
      header: 'Detail',
      render: (e) => {
        if (e.type === 'crop_cycle') {
          return `${(e.attrs.crop as string) ?? '—'} · ${(e.attrs.area_ha as number) ?? '—'} ha`;
        }
        if (e.type === 'herd') {
          return `${(e.attrs.species as string) ?? '—'} · ${(e.attrs.herd_size as number) ?? '—'} head`;
        }
        if (e.type === 'pond') {
          return `${(e.attrs.species as string) ?? '—'} · ${(e.attrs.fingerling_count as number) ?? '—'} stocked`;
        }
        if (e.type === 'processing_line') {
          return (e.attrs.process as string) ?? '—';
        }
        return `${(e.attrs.kind as string) ?? '—'} · ${(e.attrs.bird_count as number) ?? '—'} birds`;
      },
    },
    {
      key: 'status',
      header: 'Status',
      render: (e) => <StatusBadge label={titleCase(e.lifecycle_state)} tone={lifecycleTone(e.lifecycle_state)} />,
    },
    { key: 'start', header: 'Started', render: (e) => formatDate(e.start_date) },
    {
      key: 'actions',
      header: '',
      render: (e) => (
        <button
          onClick={(ev) => handleDelete(e.id, ev)}
          style={{
            background: 'none',
            border: 'none',
            color: 'var(--color-danger)',
            cursor: 'pointer',
            padding: 4,
          }}
          title="Delete"
        >
          &times;
        </button>
      ),
    },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader
        eyebrow="Production"
        title="Enterprises"
        action={
          <div style={{ display: 'flex', gap: 'var(--space-md)' }}>
            <select
              value={stateFilter}
              onChange={(e) => setStateFilter(e.target.value as LifecycleState | 'all')}
              aria-label="Filter by status"
              style={{
                padding: '6px 10px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                background: 'var(--color-surface)',
                fontSize: 13,
              }}
            >
              <option value="all">All statuses</option>
              <option value="planned">Planned</option>
              <option value="active">Active</option>
              <option value="completed">Completed</option>
              <option value="abandoned">Abandoned</option>
            </select>
            <button
              onClick={() => setIsAddModalOpen(true)}
              style={{
                background: 'var(--color-brand-deep)',
                color: 'white',
                border: 'none',
                padding: '8px 16px',
                borderRadius: 'var(--radius-md)',
                fontWeight: 600,
                cursor: 'pointer',
              }}
            >
              + Add Enterprise
            </button>
          </div>
        }
      />

      <QueryBoundary isLoading={isLoading} isError={isError}>
        <Card padding="lg">
          <DataTable
            columns={columns}
            rows={rows}
            rowKey={(e) => e.id}
            emptyMessage="No enterprises match this filter."
            onRowClick={(e) => navigate(`/enterprises/${e.id}`)}
          />
        </Card>
      </QueryBoundary>

      <Modal title="Add Enterprise" isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)}>
        <form onSubmit={handleAdd} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-lg)' }}>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Name</span>
            <input
              type="text"
              value={newName}
              onChange={(e) => setNewName(e.target.value)}
              placeholder="e.g. South Maize Field"
              required
              style={{
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
              }}
            />
          </label>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Type</span>
            <select
              value={newType}
              onChange={(e) => setNewType(e.target.value as EnterpriseType)}
              style={{
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
                background: 'var(--color-surface)',
              }}
            >
              <option value="crop_cycle">Crop</option>
              <option value="flock">Poultry</option>
              <option value="herd">Livestock</option>
              <option value="pond">Fish</option>
              <option value="processing_line">Processing</option>
            </select>
          </label>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 'var(--space-md)', marginTop: 'var(--space-md)' }}>
            <button
              type="button"
              onClick={() => setIsAddModalOpen(false)}
              style={{
                padding: '8px 16px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                background: 'none',
                cursor: 'pointer',
              }}
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={createMutation.isPending}
              style={{
                padding: '8px 16px',
                borderRadius: 'var(--radius-md)',
                border: 'none',
                background: 'var(--color-brand-deep)',
                color: 'white',
                fontWeight: 600,
                cursor: createMutation.isPending ? 'wait' : 'pointer',
              }}
            >
              {createMutation.isPending ? 'Creating...' : 'Create Enterprise'}
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
}

