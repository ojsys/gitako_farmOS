import { render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';

import { DataTable } from './DataTable';
import { KpiCard } from './KpiCard';
import { StatusBadge } from './StatusBadge';

describe('StatusBadge', () => {
  it('renders its label', () => {
    render(<StatusBadge label="On track" tone="success" />);
    expect(screen.getByText('On track')).toBeInTheDocument();
  });
});

describe('KpiCard', () => {
  it('renders label, value and hint', () => {
    render(<KpiCard label="Cash position" value="₦4.82m" hint="3 accounts" />);
    expect(screen.getByText('Cash position')).toBeInTheDocument();
    expect(screen.getByText('₦4.82m')).toBeInTheDocument();
    expect(screen.getByText('3 accounts')).toBeInTheDocument();
  });
});

describe('DataTable', () => {
  it('shows the empty message when there are no rows', () => {
    render(
      <DataTable
        columns={[{ key: 'name', header: 'Name', render: (r: { name: string }) => r.name }]}
        rows={[]}
        rowKey={(r: { name: string }) => r.name}
        emptyMessage="Nothing to show"
      />,
    );
    expect(screen.getByText('Nothing to show')).toBeInTheDocument();
  });

  it('renders rows', () => {
    render(
      <DataTable
        columns={[{ key: 'name', header: 'Name', render: (r: { name: string }) => r.name }]}
        rows={[{ name: 'Block A' }, { name: 'Pen 3' }]}
        rowKey={(r: { name: string }) => r.name}
      />,
    );
    expect(screen.getByText('Block A')).toBeInTheDocument();
    expect(screen.getByText('Pen 3')).toBeInTheDocument();
  });
});
