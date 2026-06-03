/**
 * Operating overview — mirrors /screens_download/webdashboard/Commercial _ operating overview.png.
 * KPI cards across the top, enterprise plan-vs-actual table, planned-task /
 * approval queue on the right.
 */
import { useNavigate } from 'react-router-dom';

import {
  useActivities,
  useCashPosition,
  useEnterprises,
  usePlannedTasks,
  usePnl,
} from '../../api/hooks';
import type { Enterprise, PnlEnterpriseRow } from '../../api/types';
import { Card, CardHeader } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { KpiCard } from '../../components/KpiCard';
import { PageHeader } from '../../components/PageHeader';
import { StatusBadge } from '../../components/StatusBadge';
import { formatNairaCompact, formatRelativeDay, titleCase } from '../../shared/format';
import { lifecycleTone } from '../../shared/health';

function startOfWeek(): Date {
  const d = new Date();
  const day = (d.getDay() + 6) % 7; // Monday = 0
  d.setDate(d.getDate() - day);
  d.setHours(0, 0, 0, 0);
  return d;
}

export function OperatingOverview() {
  const navigate = useNavigate();
  const cash = useCashPosition();
  const pnl = usePnl();
  const enterprises = useEnterprises();
  const activities = useActivities();
  const plannedTasks = usePlannedTasks();

  const liveEnterprises = (enterprises.data ?? []).filter((e) => e.lifecycle_state === 'active');
  const weekStart = startOfWeek().getTime();
  const activitiesThisWeek = (activities.data ?? []).filter(
    (a) => new Date(a.occurred_at).getTime() >= weekStart,
  ).length;
  const lateTasks = (plannedTasks.data ?? []).filter((t) => t.status === 'overdue');
  const upcoming = (plannedTasks.data ?? []).filter((t) => t.status !== 'done').slice(0, 6);

  const pnlByEnt = new Map<string, PnlEnterpriseRow>(
    (pnl.data?.by_enterprise ?? []).map((r) => [r.enterprise_id, r]),
  );

  const columns: Column<Enterprise>[] = [
    {
      key: 'name',
      header: 'Enterprise',
      render: (e) => (
        <div>
          <div style={{ fontWeight: 600 }}>{e.name}</div>
          <div style={{ color: 'var(--color-text-secondary)', fontSize: 12 }}>
            {titleCase(
              { crop_cycle: 'crop', herd: 'livestock', pond: 'fish', processing_line: 'processing', flock: 'poultry' }[
                e.type
              ],
            )}
          </div>
        </div>
      ),
    },
    {
      key: 'status',
      header: 'Status',
      render: (e) => <StatusBadge label={titleCase(e.lifecycle_state)} tone={lifecycleTone(e.lifecycle_state)} />,
    },
    {
      key: 'spent',
      header: 'Spent',
      align: 'right',
      render: (e) => formatNairaCompact(pnlByEnt.get(e.id)?.out_kobo ?? 0),
    },
    {
      key: 'revenue',
      header: 'Revenue',
      align: 'right',
      render: (e) => formatNairaCompact(pnlByEnt.get(e.id)?.in_kobo ?? 0),
    },
    {
      key: 'profit',
      header: 'Profit',
      align: 'right',
      render: (e) => {
        const net = pnlByEnt.get(e.id)?.net_kobo ?? 0;
        return (
          <span style={{ color: net < 0 ? 'var(--color-danger)' : 'var(--color-success)', fontWeight: 600 }}>
            {formatNairaCompact(net)}
          </span>
        );
      },
    },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader eyebrow="Current season" title="Operating overview" />

      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(4, 1fr)',
          gap: 'var(--space-lg)',
          marginBottom: 'var(--space-xl)',
        }}
      >
        <KpiCard
          label="Cash position"
          value={cash.data ? formatNairaCompact(cash.data.total_kobo) : '—'}
          hint={`${cash.data?.by_account.length ?? 0} accounts`}
        />
        <KpiCard
          label="Season profit"
          value={pnl.data ? formatNairaCompact(pnl.data.net_kobo) : '—'}
          tone={pnl.data && pnl.data.net_kobo < 0 ? 'negative' : 'positive'}
          hint="income − expense, all enterprises"
        />
        <KpiCard
          label="Live enterprises"
          value={liveEnterprises.length}
          hint={`${enterprises.data?.length ?? 0} total`}
        />
        <KpiCard label="Activities this week" value={activitiesThisWeek} hint={`${lateTasks.length} late`} />
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 'var(--space-lg)' }}>
        <Card padding="lg">
          <CardHeader title="Enterprises" subtitle="Plan vs. actual · current season" />
          <DataTable
            columns={columns}
            rows={enterprises.data ?? []}
            rowKey={(e) => e.id}
            emptyMessage="No enterprises yet. Add one to populate this view."
            onRowClick={(e) => navigate(`/enterprises/${e.id}`)}
          />
        </Card>

        <Card padding="lg">
          <CardHeader title="Awaiting attention" subtitle="Upcoming & overdue tasks" />
          {upcoming.length === 0 ? (
            <div style={{ color: 'var(--color-text-secondary)', fontSize: 13 }}>Nothing due right now.</div>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-md)' }}>
              {upcoming.map((t, i) => (
                <div key={i} style={{ display: 'flex', justifyContent: 'space-between', gap: 8 }}>
                  <div>
                    <div style={{ fontWeight: 600, fontSize: 13 }}>{t.label}</div>
                    <div style={{ color: 'var(--color-text-secondary)', fontSize: 12 }}>{t.enterprise_name}</div>
                  </div>
                  <div style={{ textAlign: 'right' }}>
                    <StatusBadge
                      label={t.status === 'overdue' ? 'Overdue' : 'Due'}
                      tone={t.status === 'overdue' ? 'danger' : 'warning'}
                    />
                    <div style={{ color: 'var(--color-text-secondary)', fontSize: 11, marginTop: 2 }}>
                      {formatRelativeDay(t.target_date)}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </Card>
      </div>
    </div>
  );
}
