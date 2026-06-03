/**
 * Derive enterprise health (on track / watch / risk) and map various backend
 * statuses to badge tones. Pure functions — unit tested.
 */
import type { BadgeTone } from '../components/StatusBadge';
import type { EnterpriseMetrics, LifecycleState, PlannedTaskStatus } from '../api/types';

export interface Health {
  label: string;
  tone: BadgeTone;
}

/**
 * Health heuristic for the dashboard enterprise table.
 *   - risk:  animal mortality > 8%, or actual cost overran budget by > 15%
 *   - watch: animal mortality > 4%, or cost overran budget by > 0%
 *   - on track: otherwise
 * `budgetKobo` is the planned spend (0/undefined → budget signal ignored).
 */
export function enterpriseHealth(metrics: EnterpriseMetrics | undefined, budgetKobo?: number): Health {
  if (!metrics) return { label: 'No data', tone: 'neutral' };

  // Mortality applies to animal enterprises (poultry, livestock, fish).
  if (metrics.type === 'flock' || metrics.type === 'herd' || metrics.type === 'pond') {
    if (metrics.mortality_pct > 8) return { label: 'Risk', tone: 'danger' };
    if (metrics.mortality_pct > 4) return { label: 'Watch', tone: 'warning' };
  }

  if (budgetKobo && budgetKobo > 0) {
    const overrun = (metrics.total_cost_kobo - budgetKobo) / budgetKobo;
    if (overrun > 0.15) return { label: 'Risk', tone: 'danger' };
    if (overrun > 0) return { label: 'Watch', tone: 'warning' };
  }

  return { label: 'On track', tone: 'success' };
}

export function lifecycleTone(state: LifecycleState): BadgeTone {
  switch (state) {
    case 'active':
      return 'success';
    case 'planned':
      return 'info';
    case 'completed':
      return 'neutral';
    case 'abandoned':
      return 'danger';
    default:
      return 'neutral';
  }
}

export function plannedTaskTone(status: PlannedTaskStatus): BadgeTone {
  switch (status) {
    case 'done':
      return 'success';
    case 'overdue':
      return 'danger';
    case 'pending':
      return 'warning';
    default:
      return 'neutral';
  }
}
