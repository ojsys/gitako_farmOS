import { useState } from 'react';

import { useAdvisories, useFarmStaff, useInviteStaff, useParties, useRemoveStaff } from '../../api/hooks';
import type { FarmRole, Membership, Party } from '../../api/types';
import { Card, CardHeader } from '../../components/Card';
import { DataTable, type Column } from '../../components/DataTable';
import { Modal } from '../../components/Modal';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge, type BadgeTone } from '../../components/StatusBadge';
import { useFarmContext } from '../../farm/FarmContext';
import { formatDate, titleCase } from '../../shared/format';

const ROLE_TONE: Record<string, BadgeTone> = {
  owner: 'success',
  manager: 'info',
  field_staff: 'neutral',
  viewer: 'neutral',
};

export function TeamPage() {
  const { farmId } = useFarmContext();
  const staff = useFarmStaff(farmId);
  const parties = useParties();
  const advisories = useAdvisories();
  const inviteMutation = useInviteStaff(farmId);
  const removeMutation = useRemoveStaff(farmId);

  const [isInviteModalOpen, setIsInviteModalOpen] = useState(false);
  const [invitePhone, setInvitePhone] = useState('');
  const [inviteRole, setInviteRole] = useState<FarmRole>('field_staff');

  const ADVISORY_TONE: Record<string, BadgeTone> = { info: 'info', action: 'warning', urgent: 'danger' };

  async function handleInvite(e: React.FormEvent) {
    e.preventDefault();
    if (!invitePhone.trim()) return;
    try {
      await inviteMutation.mutateAsync({ phone: invitePhone, role: inviteRole });
      setIsInviteModalOpen(false);
      setInvitePhone('');
    } catch (err) {
      console.error(err);
    }
  }

  async function handleRemove(membershipId: string) {
    if (!window.confirm('Are you sure you want to remove this staff member?')) return;
    try {
      await removeMutation.mutateAsync(membershipId);
    } catch (err) {
      console.error(err);
    }
  }

  const staffColumns: Column<Membership>[] = [
    { key: 'name', header: 'Name', render: (m) => <span style={{ fontWeight: 600 }}>{m.user_name || '—'}</span> },
    { key: 'phone', header: 'Phone', render: (m) => m.user_phone || '—' },
    {
      key: 'role',
      header: 'Role',
      render: (m) => <StatusBadge label={titleCase(m.role)} tone={ROLE_TONE[m.role] ?? 'neutral'} />,
    },
    {
      key: 'status',
      header: 'Status',
      render: (m) =>
        m.accepted_at ? (
          <span style={{ color: 'var(--color-text-secondary)' }}>Joined {formatDate(m.accepted_at)}</span>
        ) : (
          <StatusBadge label="Invited" tone="warning" />
        ),
    },
    {
      key: 'actions',
      header: '',
      render: (m) =>
        m.role !== 'owner' && (
          <button
            onClick={() => handleRemove(m.id)}
            style={{
              background: 'none',
              border: 'none',
              color: 'var(--color-danger)',
              cursor: 'pointer',
              fontSize: 18,
            }}
            title="Remove"
          >
            &times;
          </button>
        ),
    },
  ];

  const partyColumns: Column<Party>[] = [
    { key: 'name', header: 'Name', render: (p) => <span style={{ fontWeight: 600 }}>{p.name}</span> },
    { key: 'kind', header: 'Kind', render: (p) => titleCase(p.kind) },
    {
      key: 'contact',
      header: 'Contact',
      render: (p) => (p.contact_json?.phone as string) ?? (p.contact_json?.email as string) ?? '—',
    },
  ];

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader
        eyebrow="People"
        title="Team"
        action={
          <button
            onClick={() => setIsInviteModalOpen(true)}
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
            + Invite Staff
          </button>
        }
      />

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 'var(--space-lg)' }}>
        <QueryBoundary isLoading={staff.isLoading} isError={staff.isError}>
          <Card padding="lg">
            <CardHeader title="Staff" subtitle="Members of this farm" />
            <DataTable columns={staffColumns} rows={staff.data ?? []} rowKey={(m) => m.id} emptyMessage="No staff yet." />
          </Card>
        </QueryBoundary>

        <QueryBoundary isLoading={parties.isLoading} isError={parties.isError}>
          <Card padding="lg">
            <CardHeader title="Parties" subtitle="Suppliers, buyers, vets, officers" />
            <DataTable columns={partyColumns} rows={parties.data ?? []} rowKey={(p) => p.id} emptyMessage="No parties yet." />
          </Card>
        </QueryBoundary>
      </div>

      <div style={{ marginTop: 'var(--space-lg)' }}>
        <QueryBoundary isLoading={advisories.isLoading} isError={advisories.isError}>
          <Card padding="lg">
            <CardHeader title="Advisories" subtitle="Guidance from extension officers & vets" />
            {(advisories.data ?? []).length === 0 ? (
              <div style={{ color: 'var(--color-text-secondary)', fontSize: 13 }}>No advisories yet.</div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-md)' }}>
                {(advisories.data ?? []).map((a) => (
                  <div key={a.id} style={{ display: 'flex', gap: 10, alignItems: 'flex-start' }}>
                    <StatusBadge label={titleCase(a.severity)} tone={ADVISORY_TONE[a.severity] ?? 'neutral'} />
                    <div>
                      <div style={{ fontWeight: 600, fontSize: 13 }}>{a.title}</div>
                      {a.body && (
                        <div style={{ fontSize: 12, color: 'var(--color-text-secondary)' }}>{a.body}</div>
                      )}
                      <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 2 }}>
                        {a.officer_name} · {formatDate(a.created_at)}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </Card>
        </QueryBoundary>
      </div>

      <Modal title="Invite Staff" isOpen={isInviteModalOpen} onClose={() => setIsInviteModalOpen(false)}>
        <form onSubmit={handleInvite} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-lg)' }}>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Phone Number</span>
            <input
              type="tel"
              value={invitePhone}
              onChange={(e) => setInvitePhone(e.target.value)}
              placeholder="+234..."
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
            <span style={{ fontSize: 13, fontWeight: 500 }}>Role</span>
            <select
              value={inviteRole}
              onChange={(e) => setInviteRole(e.target.value as FarmRole)}
              style={{
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
                background: 'var(--color-surface)',
              }}
            >
              <option value="manager">Manager</option>
              <option value="field_staff">Field Staff</option>
              <option value="viewer">Viewer</option>
            </select>
          </label>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 'var(--space-md)', marginTop: 'var(--space-md)' }}>
            <button
              type="button"
              onClick={() => setIsInviteModalOpen(false)}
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
              disabled={inviteMutation.isPending}
              style={{
                padding: '8px 16px',
                borderRadius: 'var(--radius-md)',
                border: 'none',
                background: 'var(--color-brand-deep)',
                color: 'white',
                fontWeight: 600,
                cursor: inviteMutation.isPending ? 'wait' : 'pointer',
              }}
            >
              {inviteMutation.isPending ? 'Inviting...' : 'Send Invite'}
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
}

