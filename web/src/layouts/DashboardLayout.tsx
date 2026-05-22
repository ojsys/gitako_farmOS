import { Link, NavLink, Outlet } from 'react-router-dom';

/**
 * Dashboard chrome — left rail + top bar + content slot.
 * Modeled on /screens_download/webdashboard/Commercial _ operating overview.png.
 */
export function DashboardLayout() {
  return (
    <div
      style={{
        display: 'grid',
        gridTemplateColumns: '240px 1fr',
        gridTemplateRows: '64px 1fr',
        height: '100vh',
      }}
    >
      <header
        style={{
          gridColumn: '1 / -1',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          padding: '0 var(--space-xl)',
          background: 'var(--color-surface)',
          borderBottom: '1px solid var(--color-border)',
        }}
      >
        <Link
          to="/"
          style={{
            color: 'var(--color-brand)',
            textDecoration: 'none',
            fontWeight: 700,
            fontSize: 18,
          }}
        >
          Gitako <span style={{ color: 'var(--color-text-secondary)', fontWeight: 400, fontSize: 12 }}>v0.1</span>
        </Link>
        <div style={{ color: 'var(--color-text-secondary)' }}>Lekan Adesina Farms · 2026 wet season</div>
      </header>

      <nav
        style={{
          background: 'var(--color-surface)',
          borderRight: '1px solid var(--color-border)',
          padding: 'var(--space-xl) var(--space-md)',
          display: 'flex',
          flexDirection: 'column',
          gap: 4,
        }}
      >
        <NavItem to="/" label="Dashboard" />
        <NavItem to="/enterprises" label="Enterprises" />
        <NavItem to="/records" label="Records" />
        <NavItem to="/inventory" label="Inventory" />
        <NavItem to="/money" label="Money" />
        <NavItem to="/team" label="Team" />
        <NavItem to="/reports" label="Reports" />
      </nav>

      <main style={{ background: 'var(--color-bg)', overflow: 'auto' }}>
        <Outlet />
      </main>
    </div>
  );
}

function NavItem({ to, label }: { to: string; label: string }) {
  return (
    <NavLink
      to={to}
      end={to === '/'}
      style={({ isActive }) => ({
        padding: '10px 12px',
        borderRadius: 'var(--radius-md)',
        color: isActive ? 'var(--color-brand-deep)' : 'var(--color-text)',
        background: isActive ? 'var(--color-brand-soft)' : 'transparent',
        textDecoration: 'none',
        fontWeight: isActive ? 600 : 500,
      })}
    >
      {label}
    </NavLink>
  );
}
