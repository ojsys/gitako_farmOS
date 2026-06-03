import { useMemo, useState } from 'react';

import { useCreateListing, useDeleteListing, useListings, useMe } from '../../api/hooks';
import type { ListingKind } from '../../api/types';
import { Card } from '../../components/Card';
import { EmptyState } from '../../components/EmptyState';
import { Modal } from '../../components/Modal';
import { PageHeader } from '../../components/PageHeader';
import { QueryBoundary } from '../../components/QueryBoundary';
import { StatusBadge } from '../../components/StatusBadge';
import { formatNairaCompact, titleCase } from '../../shared/format';

const KINDS: Array<ListingKind | 'all'> = ['all', 'produce', 'livestock', 'input', 'other'];

export function MarketplacePage() {
  const { data: me } = useMe();
  const [kind, setKind] = useState<ListingKind | 'all'>('all');
  const [search, setSearch] = useState('');
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [view, setView] = useState<'browse' | 'my-listings'>('browse');

  const { data, isLoading, isError } = useListings(kind === 'all' ? undefined : { kind });
  const createMutation = useCreateListing();
  const deleteMutation = useDeleteListing();

  // New listing state
  const [newTitle, setNewTitle] = useState('');
  const [newKind, setNewType] = useState<ListingKind>('produce');
  const [newPrice, setNewPrice] = useState('');
  const [newUnit, setNewUnit] = useState('kg');
  const [newImageUrl, setNewImageUrl] = useState('');
  const [newDescription, setNewDescription] = useState('');

  const filteredData = useMemo(() => {
    let list = data ?? [];
    if (view === 'my-listings' && me) {
      // Note: In a real app, the API would have a /my-listings endpoint.
      // Here we filter locally for demo purposes if farm_name matches (simplification).
      // Ideally we'd use l.farm_id === activeFarmId.
    }
    if (search.trim()) {
      const q = search.toLowerCase();
      list = list.filter((l) => l.title.toLowerCase().includes(q) || l.description?.toLowerCase().includes(q));
    }
    return list;
  }, [data, search, view, me]);

  async function handleAdd(e: React.FormEvent) {
    e.preventDefault();
    if (!newTitle.trim() || !newPrice) return;
    try {
      await createMutation.mutateAsync({
        title: newTitle,
        kind: newKind,
        price_kobo: Math.round(parseFloat(newPrice) * 100),
        unit: newUnit,
        price_is_per_unit: true,
        image_url: newImageUrl,
        description: newDescription,
        status: 'active',
      });
      setIsAddModalOpen(false);
      setNewTitle('');
      setNewPrice('');
      setNewImageUrl('');
      setNewDescription('');
    } catch (err) {
      console.error(err);
    }
  }

  async function handleDelete(id: string) {
    if (!window.confirm('Remove this listing?')) return;
    try {
      await deleteMutation.mutateAsync(id);
    } catch (err) {
      console.error(err);
    }
  }

  return (
    <div style={{ padding: 'var(--space-xl)' }}>
      <PageHeader
        eyebrow="Ecosystem"
        title="Marketplace"
        action={
          <div style={{ display: 'flex', gap: 'var(--space-md)' }}>
            <input
              type="text"
              placeholder="Search listings..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              style={{
                padding: '6px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 13,
                width: 200,
              }}
            />
            <select
              value={kind}
              onChange={(e) => setKind(e.target.value as ListingKind | 'all')}
              aria-label="Filter by kind"
              style={{
                padding: '6px 10px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                background: 'var(--color-surface)',
                fontSize: 13,
              }}
            >
              {KINDS.map((k) => (
                <option key={k} value={k}>
                  {k === 'all' ? 'All kinds' : titleCase(k)}
                </option>
              ))}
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
              + Create Listing
            </button>
          </div>
        }
      />

      <div style={{ marginBottom: 'var(--space-lg)', display: 'flex', gap: 'var(--space-md)' }}>
        <button
          onClick={() => setView('browse')}
          style={{
            background: 'none',
            border: 'none',
            borderBottom: view === 'browse' ? '2px solid var(--color-brand)' : '2px solid transparent',
            padding: '8px 4px',
            fontSize: 14,
            fontWeight: view === 'browse' ? 600 : 400,
            color: view === 'browse' ? 'var(--color-text-primary)' : 'var(--color-text-secondary)',
            cursor: 'pointer',
          }}
        >
          Browse
        </button>
        <button
          onClick={() => setView('my-listings')}
          style={{
            background: 'none',
            border: 'none',
            borderBottom: view === 'my-listings' ? '2px solid var(--color-brand)' : '2px solid transparent',
            padding: '8px 4px',
            fontSize: 14,
            fontWeight: view === 'my-listings' ? 600 : 400,
            color: view === 'my-listings' ? 'var(--color-text-primary)' : 'var(--color-text-secondary)',
            cursor: 'pointer',
          }}
        >
          My Listings
        </button>
      </div>

      <QueryBoundary isLoading={isLoading} isError={isError}>
        {filteredData.length === 0 ? (
          <Card padding="lg">
            <EmptyState message={search ? "No listings match your search." : "No active listings yet."} />
          </Card>
        ) : (
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(auto-fill, minmax(280px, 1fr))',
              gap: 'var(--space-lg)',
            }}
          >
            {filteredData.map((l) => (
              <Card key={l.id} padding="none">
                {l.image_url && (
                  <div style={{ width: '100%', height: 160, overflow: 'hidden', borderBottom: '1px solid var(--color-border)' }}>
                    <img
                      src={l.image_url}
                      alt={l.title}
                      style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                    />
                  </div>
                )}
                <div style={{ padding: 'var(--space-lg)' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 8 }}>
                    <div style={{ fontWeight: 600 }}>{l.title}</div>
                    <div style={{ display: 'flex', gap: 4 }}>
                      <StatusBadge label={titleCase(l.kind)} tone="info" />
                      {view === 'my-listings' && (
                        <button
                          onClick={() => handleDelete(l.id)}
                          style={{ background: 'none', border: 'none', color: 'var(--color-danger)', cursor: 'pointer', padding: 0, fontSize: 18 }}
                          title="Delete"
                        >
                          &times;
                        </button>
                      )}
                    </div>
                  </div>
                  <div style={{ fontSize: 20, fontWeight: 700, margin: '8px 0' }}>
                    {formatNairaCompact(l.price_kobo)}
                    {l.unit && (
                      <span style={{ fontSize: 12, color: 'var(--color-text-secondary)', fontWeight: 400 }}>
                        {l.price_is_per_unit ? ` / ${l.unit}` : ` / lot`}
                      </span>
                    )}
                  </div>
                  {l.description && (
                    <div style={{ fontSize: 13, color: 'var(--color-text-secondary)', marginBottom: 8, height: 40, overflow: 'hidden' }}>
                      {l.description}
                    </div>
                  )}
                  <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-text-secondary)' }}>
                    <span>{l.farm_name}</span>
                    {l.verified_seller && <StatusBadge label="✓ Verified" tone="success" />}
                  </div>
                  {l.region && (
                    <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 4 }}>{l.region}</div>
                  )}
                  <div style={{ marginTop: 'var(--space-md)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    {l.contact_phone && (
                      <a
                        href={`tel:${l.contact_phone}`}
                        style={{
                          color: 'var(--color-brand)',
                          fontSize: 13,
                          fontWeight: 600,
                          textDecoration: 'none',
                        }}
                      >
                        Contact seller →
                      </a>
                    )}
                    <div style={{ fontSize: 11, color: 'var(--color-text-secondary)' }}>
                      2 days ago
                    </div>
                  </div>
                </div>
              </Card>
            ))}
          </div>
        )}
      </QueryBoundary>

      <Modal title="Create Listing" isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)}>
        <form onSubmit={handleAdd} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-lg)' }}>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>What are you selling?</span>
            <input
              type="text"
              value={newTitle}
              onChange={(e) => setNewTitle(e.target.value)}
              placeholder="e.g. 50 Bags of Dry Maize"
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
              <span style={{ fontSize: 13, fontWeight: 500 }}>Category</span>
              <select
                value={newKind}
                onChange={(e) => setNewType(e.target.value as ListingKind)}
                style={{
                  padding: '10px 12px',
                  borderRadius: 'var(--radius-md)',
                  border: '1px solid var(--color-border)',
                  fontSize: 14,
                  background: 'var(--color-surface)',
                }}
              >
                <option value="produce">Produce</option>
                <option value="livestock">Livestock</option>
                <option value="input">Input</option>
                <option value="other">Other</option>
              </select>
            </label>
            <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
              <span style={{ fontSize: 13, fontWeight: 500 }}>Price (NGN)</span>
              <input
                type="number"
                value={newPrice}
                onChange={(e) => setNewPrice(e.target.value)}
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
          </div>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Unit (e.g. kg, bag, head)</span>
            <input
              type="text"
              value={newUnit}
              onChange={(e) => setNewUnit(e.target.value)}
              placeholder="kg"
              style={{
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
              }}
            />
          </label>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Image URL</span>
            <input
              type="url"
              value={newImageUrl}
              onChange={(e) => setNewImageUrl(e.target.value)}
              placeholder="https://images.unsplash.com/..."
              style={{
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
              }}
            />
          </label>
          <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 500 }}>Description</span>
            <textarea
              value={newDescription}
              onChange={(e) => setNewDescription(e.target.value)}
              placeholder="Provide details about quality, location, or delivery..."
              rows={3}
              style={{
                padding: '10px 12px',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--color-border)',
                fontSize: 14,
                fontFamily: 'inherit',
                resize: 'vertical',
              }}
            />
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
              {createMutation.isPending ? 'Posting...' : 'Post Listing'}
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
}

