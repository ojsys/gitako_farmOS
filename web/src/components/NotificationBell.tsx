import { useEffect, useRef, useState } from 'react';

import { useMarkAllRead, useMarkNotificationRead, useNotifications, useUnreadCount } from '../api/hooks';
import { formatRelativeDay } from '../shared/format';

export function NotificationBell() {
  const [open, setOpen] = useState(false);
  const ref = useRef<HTMLDivElement>(null);
  const unread = useUnreadCount();
  const notifications = useNotifications();
  const markAll = useMarkAllRead();
  const markOne = useMarkNotificationRead();

  useEffect(() => {
    function onClick(e: MouseEvent) {
      if (ref.current && !ref.current.contains(e.target as Node)) setOpen(false);
    }
    document.addEventListener('mousedown', onClick);
    return () => document.removeEventListener('mousedown', onClick);
  }, []);

  const count = unread.data ?? 0;
  const items = notifications.data ?? [];

  return (
    <div ref={ref} style={{ position: 'relative' }}>
      <button
        onClick={() => setOpen((o) => !o)}
        aria-label={`Notifications${count ? `, ${count} unread` : ''}`}
        style={{
          position: 'relative',
          width: 36,
          height: 36,
          borderRadius: 'var(--radius-md)',
          border: '1px solid var(--color-border)',
          background: 'var(--color-surface)',
          cursor: 'pointer',
          fontSize: 16,
        }}
      >
        🔔
        {count > 0 && (
          <span
            style={{
              position: 'absolute',
              top: -6,
              right: -6,
              minWidth: 18,
              height: 18,
              padding: '0 4px',
              borderRadius: 999,
              background: 'var(--color-danger)',
              color: '#fff',
              fontSize: 11,
              fontWeight: 700,
              lineHeight: '18px',
              textAlign: 'center',
            }}
          >
            {count > 99 ? '99+' : count}
          </span>
        )}
      </button>

      {open && (
        <div
          style={{
            position: 'absolute',
            right: 0,
            top: 44,
            width: 340,
            maxHeight: 420,
            overflowY: 'auto',
            background: 'var(--color-surface)',
            border: '1px solid var(--color-border)',
            borderRadius: 'var(--radius-lg)',
            boxShadow: '0 8px 24px rgba(0,0,0,0.12)',
            zIndex: 50,
          }}
        >
          <div
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              padding: 'var(--space-md) var(--space-lg)',
              borderBottom: '1px solid var(--color-divider)',
            }}
          >
            <strong style={{ fontSize: 14 }}>Notifications</strong>
            {count > 0 && (
              <button
                onClick={() => markAll.mutate()}
                style={{
                  border: 'none',
                  background: 'transparent',
                  color: 'var(--color-brand)',
                  cursor: 'pointer',
                  fontSize: 12,
                  fontWeight: 600,
                }}
              >
                Mark all read
              </button>
            )}
          </div>

          {items.length === 0 ? (
            <div style={{ padding: 'var(--space-xl)', color: 'var(--color-text-secondary)', fontSize: 13, textAlign: 'center' }}>
              No notifications.
            </div>
          ) : (
            items.map((n) => (
              <button
                key={n.id}
                onClick={() => !n.is_read && markOne.mutate(n.id)}
                style={{
                  display: 'block',
                  width: '100%',
                  textAlign: 'left',
                  border: 'none',
                  borderBottom: '1px solid var(--color-divider)',
                  background: n.is_read ? 'transparent' : 'var(--color-brand-soft)',
                  padding: 'var(--space-md) var(--space-lg)',
                  cursor: n.is_read ? 'default' : 'pointer',
                }}
              >
                <div style={{ fontWeight: 600, fontSize: 13 }}>{n.title}</div>
                {n.body && <div style={{ fontSize: 12, color: 'var(--color-text-secondary)', marginTop: 2 }}>{n.body}</div>}
                <div style={{ fontSize: 11, color: 'var(--color-text-secondary)', marginTop: 4 }}>
                  {formatRelativeDay(n.created_at)}
                </div>
              </button>
            ))
          )}
        </div>
      )}
    </div>
  );
}
