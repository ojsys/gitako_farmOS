/** Display formatters. Money lives in integer kobo (NGN x 100) end to end. */

function trimNum(n: number): string {
  // Up to 2 decimals, trailing zeros dropped: 4.82, 14.6, 1, 970
  return n
    .toFixed(2)
    .replace(/\.?0+$/, '');
}

/** Compact naira from kobo: ₦4.82m, ₦970k, ₦540. */
export function formatNairaCompact(kobo: number): string {
  const naira = kobo / 100;
  const sign = naira < 0 ? '-' : '';
  const abs = Math.abs(naira);
  if (abs >= 1_000_000) return `${sign}₦${trimNum(abs / 1_000_000)}m`;
  if (abs >= 1_000) return `${sign}₦${trimNum(abs / 1_000)}k`;
  return `${sign}₦${Math.round(abs).toLocaleString('en-NG')}`;
}

/** Full naira from kobo: ₦4,820,000. */
export function formatNaira(kobo: number): string {
  const naira = kobo / 100;
  return `₦${naira.toLocaleString('en-NG', { maximumFractionDigits: 0 })}`;
}

export function formatNumber(n: number, maxDecimals = 1): string {
  return n.toLocaleString('en-NG', { maximumFractionDigits: maxDecimals });
}

export function formatDate(iso: string | null | undefined): string {
  if (!iso) return '—';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return '—';
  return d.toLocaleDateString('en-NG', { day: 'numeric', month: 'short', year: 'numeric' });
}

export function formatRelativeDay(iso: string | null | undefined): string {
  if (!iso) return '—';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return '—';
  // Compare calendar days, not elapsed time — otherwise a date later *today*
  // rounds up to "Tomorrow". Floor both to local midnight first.
  const target = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
  const now = new Date();
  const midnight = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  const days = Math.round((target - midnight) / 86_400_000);
  if (days === 0) return 'Today';
  if (days === 1) return 'Tomorrow';
  if (days === -1) return 'Yesterday';
  if (days < 0) return `${-days} days ago`;
  return `in ${days} days`;
}

export function titleCase(s: string): string {
  return s.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());
}
