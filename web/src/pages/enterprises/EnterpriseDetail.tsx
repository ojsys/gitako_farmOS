import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';

import { useActivities, useEnterprise, useEnterpriseMetrics, useUpdateEnterprise, useCreateListing } from '../../api/hooks';
import type {
  CropMetrics,
  EnterpriseMetrics,
  FlockMetrics,
  HerdMetrics,
  LifecycleState,
  PondMetrics,
  ProcessingMetrics,
} from '../../api/types';
import { Card, CardHeader } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { KpiCard } from '../../components/KpiCard';
import { Modal } from '../../components/Modal';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge } from '../../components/StatusBadge';
import type { Activity } from '../../api/types';
import { formatDate, formatNairaCompact, formatNumber, titleCase } from '../../shared/format';
import { lifecycleTone } from '../../shared/health';

export function EnterpriseDetail() {
  const { id } = useParams<{ id: string }>();
  const enterprise = useEnterprise(id ?? null);
  const metrics = useEnterpriseMetrics(id ?? null);
  const activities = useActivities({ enterprise: id });
  const updateMutation = useUpdateEnterprise();
  const createListingMutation = useCreateListing();

  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [isSellModalOpen, setIsSellModalOpen] = useState(false);
  const [editName, setEditName] = useState('');
  const [editStatus, setEditStatus] = useState<LifecycleState>('active');

  // Sell form state
  const [sellTitle, setSellTitle] = useState('');
  const [sellPrice, setSellPrice] = useState('');
  const [sellUnit, setSellUnit] = useState('kg');
  const [sellImageUrl, setSellImageUrl] = useState('');

  const e = enterprise.data;

  const handleEditOpen = () => {
    if (e) {
      setEditName(e.name);
      setEditStatus(e.lifecycle_state);
      setIsEditModalOpen(true);
    }
  };

  const handleSellOpen = () => {
    if (e) {
      setSellTitle(e.name);
      setIsSellModalOpen(true);
    }
  };

  async function handleSell(ev: React.FormEvent) {
    ev.preventDefault();
    if (!e || !sellTitle.trim() || !sellPrice) return;
    try {
      await createListingMutation.mutateAsync({
        title: sellTitle,
        kind: e.type === 'crop_cycle' ? 'produce' : 'livestock',
        price_kobo: Math.round(parseFloat(sellPrice) * 100),
        unit: sellUnit,
        price_is_per_unit: true,
        image_url: sellImageUrl,
        description: `Freshly harvested from ${e.name}`,
        status: 'active',
      });
      setIsSellModalOpen(false);
      setSellPrice('');
      setSellImageUrl('');
      alert('Listing posted to marketplace!');
    } catch (err) {
      console.error(err);
    }
  }

  async function handleUpdate(ev: React.FormEvent) {
    ev.preventDefault();
    if (!id || !editName.trim()) return;
    try {
      await updateMutation.mutateAsync({
        id,
        name: editName,
        lifecycle_state: editStatus,
      });
      setIsEditModalOpen(false);
    } catch (err) {
      console.error(err);
    }
  }

  const activityColumns: Column<Activity>[] = [
    { key: 'type', header: 'Activity', render: (a) => titleCase(a.type) },
    { key: 'when', header: 'When', render: (a) => formatDate(a.occurred_at) },
    { key: 'by', header: 'By', render: (a) => a.performed_by_label ?? a.actor_user_phone ?? '—' },
    { key: 'cost', header: 'Cost', align: 'right', render: (a) => formatNairaCompact(a.cost_kobo) },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <Link to="/enterprises" style={{ color: 'var(--color-text-secondary)', fontSize: 13, textDecoration: 'none' }}>
        ← Enterprises
      </Link>
      <QueryBoundary isLoading={enterprise.isLoading} isError={enterprise.isError}>
        {e && (
          <>
            <PageHeader
              eyebrow={
                {
                  crop_cycle: 'Crop cycle',
                  herd: 'Livestock herd',
                  pond: 'Fish pond',
                  processing_line: 'Processing line',
                  flock: 'Poultry flock',
                }[e.type]
              }
              title={e.name}
              action={
                <div style={{ display: 'flex', gap: 'var(--space-md)', alignItems: 'center' }}>
                  <StatusBadge label={titleCase(e.lifecycle_state)} tone={lifecycleTone(e.lifecycle_state)} />
                  <button
                    onClick={handleSellOpen}
                    style={{
                      background: 'var(--color-brand)',
                      color: 'white',
                      border: 'none',
                      padding: '6px 12px',
                      borderRadius: 'var(--radius-md)',
                      fontSize: 13,
                      fontWeight: 600,
                      cursor: 'pointer',
                    }}
                  >
                    Sell Produce
                  </button>
                  <button
                    onClick={handleEditOpen}
                    style={{
                      background: 'none',
                      border: '1px solid var(--color-border)',
                      padding: '6px 12px',
                      borderRadius: 'var(--radius-md)',
                      fontSize: 13,
                      fontWeight: 600,
                      cursor: 'pointer',
                    }}
                  >
                    Edit
                  </button>
                </div>
              }
            />

            <QueryBoundary isLoading={metrics.isLoading} isError={metrics.isError}>
              {metrics.data && <MetricsGrid metrics={metrics.data} />}
            </QueryBoundary>

            <Card padding="lg" style={{ marginTop: 'var(--space-xl)' }}>
              <CardHeader title="Activity log" subtitle={`${activities.data?.length ?? 0} recorded`} />
              <DataTable
                columns={activityColumns}
                rows={activities.data ?? []}
                rowKey={(a) => a.id}
                emptyMessage="No activities logged for this enterprise yet."
              />
            </Card>

            <Modal title="Sell Produce" isOpen={isSellModalOpen} onClose={() => setIsSellModalOpen(false)}>
              <form onSubmit={handleSell} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-lg)' }}>
                <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
                  <span style={{ fontSize: 13, fontWeight: 500 }}>Listing Title</span>
                  <input
                    type="text"
                    value={sellTitle}
                    onChange={(e) => setSellTitle(e.target.value)}
                    required
                    style={{
                      padding: '10px 12px',
                      borderRadius: 'var(--radius-md)',
                      border: '1px solid var(--color-border)',
                      fontSize: 14,
                    }}
                  />
                </label>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 'var(--space-md)' }}>
                  <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
                    <span style={{ fontSize: 13, fontWeight: 500 }}>Price (NGN)</span>
                    <input
                      type="number"
                      value={sellPrice}
                      onChange={(e) => setSellPrice(e.target.value)}
                      placeholder="0.00"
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
                    <span style={{ fontSize: 13, fontWeight: 500 }}>Unit</span>
                    <input
                      type="text"
                      value={sellUnit}
                      onChange={(e) => setSellUnit(e.target.value)}
                      placeholder="kg"
                      required
                      style={{
                        padding: '10px 12px',
                        borderRadius: 'var(--radius-md)',
                        border: '1px solid var(--color-border)',
                        fontSize: 14,
                      }}
                    />
                  </label>
                </div>
                <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
                  <span style={{ fontSize: 13, fontWeight: 500 }}>Image URL</span>
                  <input
                    type="url"
                    value={sellImageUrl}
                    onChange={(e) => setSellImageUrl(e.target.value)}
                    placeholder="https://images.unsplash.com/..."
                    style={{
                      padding: '10px 12px',
                      borderRadius: 'var(--radius-md)',
                      border: '1px solid var(--color-border)',
                      fontSize: 14,
                    }}
                  />
                </label>
                <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 'var(--space-md)', marginTop: 'var(--space-md)' }}>
                  <button
                    type="button"
                    onClick={() => setIsSellModalOpen(false)}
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
                    disabled={createListingMutation.isPending}
                    style={{
                      padding: '8px 16px',
                      borderRadius: 'var(--radius-md)',
                      border: 'none',
                      background: 'var(--color-brand-deep)',
                      color: 'white',
                      fontWeight: 600,
                      cursor: createListingMutation.isPending ? 'wait' : 'pointer',
                    }}
                  >
                    {createListingMutation.isPending ? 'Posting...' : 'Post Listing'}
                  </button>
                </div>
              </form>
            </Modal>

            <Modal title="Edit Enterprise" isOpen={isEditModalOpen} onClose={() => setIsEditModalOpen(false)}>
              <form onSubmit={handleUpdate} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-lg)' }}>
                <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
                  <span style={{ fontSize: 13, fontWeight: 500 }}>Name</span>
                  <input
                    type="text"
                    value={editName}
                    onChange={(e) => setEditName(e.target.value)}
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
                  <span style={{ fontSize: 13, fontWeight: 500 }}>Status</span>
                  <select
                    value={editStatus}
                    onChange={(e) => setEditStatus(e.target.value as LifecycleState)}
                    style={{
                      padding: '10px 12px',
                      borderRadius: 'var(--radius-md)',
                      border: '1px solid var(--color-border)',
                      fontSize: 14,
                      background: 'var(--color-surface)',
                    }}
                  >
                    <option value="planned">Planned</option>
                    <option value="active">Active</option>
                    <option value="completed">Completed</option>
                    <option value="abandoned">Abandoned</option>
                  </select>
                </label>
                <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 'var(--space-md)', marginTop: 'var(--space-md)' }}>
                  <button
                    type="button"
                    onClick={() => setIsEditModalOpen(false)}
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
                    disabled={updateMutation.isPending}
                    style={{
                      padding: '8px 16px',
                      borderRadius: 'var(--radius-md)',
                      border: 'none',
                      background: 'var(--color-brand-deep)',
                      color: 'white',
                      fontWeight: 600,
                      cursor: updateMutation.isPending ? 'wait' : 'pointer',
                    }}
                  >
                    {updateMutation.isPending ? 'Saving...' : 'Save Changes'}
                  </button>
                </div>
              </form>
            </Modal>
          </>
        )}
      </QueryBoundary>
    </div>
  );
}

function MetricsGrid({ metrics }: { metrics: EnterpriseMetrics }) {
  const marginTone = metrics.gross_margin_kobo < 0 ? 'negative' : 'positive';
  const moneyCards = (
    <>
      <KpiCard label="Total cost" value={formatNairaCompact(metrics.total_cost_kobo)} />
      <KpiCard label="Revenue" value={formatNairaCompact(metrics.gross_revenue_kobo)} />
      <KpiCard
        label={`Gross margin · ${metrics.margin_status}`}
        value={formatNairaCompact(metrics.gross_margin_kobo)}
        tone={marginTone}
      />
    </>
  );

  if (metrics.type === 'crop_cycle') {
    const m = metrics as CropMetrics;
    return (
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 'var(--space-lg)' }}>
        <KpiCard label="Yield / hectare" value={`${formatNumber(m.yield_kg_per_ha)} kg`} hint={`${m.area_ha} ha`} />
        <KpiCard label="Harvest" value={`${formatNumber(m.harvest_kg)} kg`} hint={m.crop || '—'} />
        {moneyCards}
      </div>
    );
  }

  if (metrics.type === 'herd') {
    const m = metrics as HerdMetrics;
    return (
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 'var(--space-lg)' }}>
        <KpiCard
          label="Mortality"
          value={`${formatNumber(m.mortality_pct)}%`}
          tone={m.mortality_pct > 8 ? 'negative' : 'default'}
          hint={`${m.current_count}/${m.initial_herd_size} head`}
        />
        <KpiCard
          label="Avg daily gain"
          value={m.avg_daily_gain_kg != null ? `${formatNumber(m.avg_daily_gain_kg, 2)} kg/day` : '—'}
          hint={`${m.days_on_farm} days on farm`}
        />
        <KpiCard
          label="Avg weight"
          value={`${formatNumber(m.latest_avg_weight_kg)} kg`}
          hint={`${formatNumber(m.total_feed_kg)} kg feed`}
        />
        <KpiCard
          label="Breeding"
          value={`${m.births_count} births`}
          hint={`${m.matings_count} matings · ${m.weanings_count} weaned`}
        />
        {moneyCards}
      </div>
    );
  }

  if (metrics.type === 'processing_line') {
    const m = metrics as ProcessingMetrics;
    return (
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 'var(--space-lg)' }}>
        <KpiCard
          label="Yield ratio"
          value={m.yield_ratio ? `${formatNumber(m.yield_ratio * 100)}%` : '—'}
          hint={`${m.runs_count} runs`}
        />
        <KpiCard label="Output" value={`${formatNumber(m.total_output_kg)} kg`} hint={m.output_item || '—'} />
        <KpiCard label="Input" value={`${formatNumber(m.total_input_kg)} kg`} hint={m.input_item || '—'} />
        <KpiCard
          label={`Margin · ${m.margin_status}`}
          value={formatNairaCompact(m.gross_margin_kobo)}
          tone={marginTone}
        />
      </div>
    );
  }

  if (metrics.type === 'pond') {
    const m = metrics as PondMetrics;
    return (
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 'var(--space-lg)' }}>
        <KpiCard label="FCR" value={m.fcr ? formatNumber(m.fcr, 2) : '—'} hint={`${m.days_in_culture} days in culture`} />
        <KpiCard
          label="Survival"
          value={`${formatNumber(m.survival_pct)}%`}
          tone={m.survival_pct < 70 ? 'negative' : 'default'}
          hint={`${m.current_count}/${m.initial_fingerling_count} fish`}
        />
        <KpiCard label="Avg weight" value={`${formatNumber(m.latest_avg_weight_g)} g`} hint={`${formatNumber(m.total_feed_kg)} kg feed`} />
        <KpiCard
          label={`Margin · ${m.margin_status}`}
          value={formatNairaCompact(m.gross_margin_kobo)}
          tone={marginTone}
        />
      </div>
    );
  }

  const m = metrics as FlockMetrics;
  return (
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 'var(--space-lg)' }}>
      <KpiCard label="FCR" value={m.fcr ? formatNumber(m.fcr, 2) : '—'} hint={`${m.days_on_feed} days on feed`} />
      <KpiCard
        label="Mortality"
        value={`${formatNumber(m.mortality_pct)}%`}
        tone={m.mortality_pct > 8 ? 'negative' : 'default'}
        hint={`${m.current_count}/${m.initial_bird_count} birds`}
      />
      <KpiCard label="Avg weight" value={`${formatNumber(m.latest_avg_weight_g)} g`} hint={`${formatNumber(m.total_feed_kg)} kg feed`} />
      <KpiCard
        label={`Margin · ${m.margin_status}`}
        value={formatNairaCompact(m.gross_margin_kobo)}
        tone={marginTone}
      />
    </div>
  );
}
