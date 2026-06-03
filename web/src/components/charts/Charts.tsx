/** Thin, themed Recharts wrappers used by the Reports + Money pages. */
import {
  Bar,
  BarChart,
  Cell,
  Legend,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

import { formatNairaCompact } from '../../shared/format';
import { EmptyState } from '../EmptyState';

const PALETTE = ['#2C7A4B', '#B8761F', '#2B6CB0', '#B23A2B', '#1F8B4C', '#6B4FA0', '#0F3D24'];

export interface NamedValue {
  name: string;
  value: number; // kobo
}

export function DonutChart({ data, emptyMessage = 'No data yet.' }: { data: NamedValue[]; emptyMessage?: string }) {
  const positive = data.filter((d) => d.value > 0);
  if (positive.length === 0) return <EmptyState message={emptyMessage} />;
  return (
    <ResponsiveContainer width="100%" height={260}>
      <PieChart>
        <Pie data={positive} dataKey="value" nameKey="name" innerRadius={60} outerRadius={95} paddingAngle={2}>
          {positive.map((_, i) => (
            <Cell key={i} fill={PALETTE[i % PALETTE.length]} />
          ))}
        </Pie>
        <Tooltip formatter={(v: number) => formatNairaCompact(v)} />
        <Legend />
      </PieChart>
    </ResponsiveContainer>
  );
}

export function MoneyBarChart({
  data,
  emptyMessage = 'No data yet.',
}: {
  data: NamedValue[];
  emptyMessage?: string;
}) {
  if (data.length === 0) return <EmptyState message={emptyMessage} />;
  return (
    <ResponsiveContainer width="100%" height={280}>
      <BarChart data={data} margin={{ top: 8, right: 16, bottom: 8, left: 8 }}>
        <XAxis dataKey="name" tick={{ fontSize: 11 }} interval={0} angle={-15} textAnchor="end" height={50} />
        <YAxis tickFormatter={(v: number) => formatNairaCompact(v)} tick={{ fontSize: 11 }} width={70} />
        <Tooltip formatter={(v: number) => formatNairaCompact(v)} />
        <Bar dataKey="value" radius={[4, 4, 0, 0]}>
          {data.map((d, i) => (
            <Cell key={i} fill={d.value < 0 ? 'var(--color-danger)' : PALETTE[i % PALETTE.length]} />
          ))}
        </Bar>
      </BarChart>
    </ResponsiveContainer>
  );
}
