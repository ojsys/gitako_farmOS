import { describe, expect, it } from 'vitest';

import { enterpriseHealth, lifecycleTone, plannedTaskTone } from './health';
import type { CropMetrics, FlockMetrics, HerdMetrics } from '../api/types';

const herd = (mortalityPct: number): HerdMetrics => ({
  enterprise_id: 'h1',
  type: 'herd',
  lifecycle_state: 'active',
  species: 'goat',
  breed: 'Kano Brown',
  acquisition_date: '2026-01-01',
  initial_herd_size: 50,
  current_count: 48,
  mortality_count: 2,
  mortality_pct: mortalityPct,
  births_count: 0,
  weanings_count: 0,
  matings_count: 0,
  total_feed_kg: 100,
  latest_avg_weight_kg: 24,
  avg_daily_gain_kg: 0.2,
  days_on_farm: 60,
  total_cost_kobo: 0,
  gross_revenue_kobo: 0,
  gross_margin_kobo: 0,
  margin_status: 'projected',
});

const flock = (mortalityPct: number, costKobo = 0): FlockMetrics => ({
  enterprise_id: 'e1',
  type: 'flock',
  lifecycle_state: 'active',
  kind: 'broiler',
  batch_id: 'B17',
  stocking_date: '2026-01-01',
  initial_bird_count: 1000,
  current_count: 950,
  mortality_count: 50,
  mortality_pct: mortalityPct,
  total_feed_kg: 100,
  latest_avg_weight_g: 1800,
  total_weight_g: 1_710_000,
  fcr: 1.7,
  days_on_feed: 42,
  projected_market_weight_g: 2200,
  total_cost_kobo: costKobo,
  gross_revenue_kobo: 0,
  gross_margin_kobo: 0,
  margin_status: 'projected',
});

const crop = (costKobo: number): CropMetrics => ({
  enterprise_id: 'c1',
  type: 'crop_cycle',
  lifecycle_state: 'active',
  crop: 'maize',
  variety: '',
  planting_date: '2026-03-01',
  area_ha: 5,
  harvest_kg: 0,
  yield_kg_per_ha: 0,
  total_cost_kobo: costKobo,
  gross_revenue_kobo: 0,
  gross_margin_kobo: 0,
  margin_status: 'projected',
});

describe('enterpriseHealth', () => {
  it('returns No data without metrics', () => {
    expect(enterpriseHealth(undefined).tone).toBe('neutral');
  });
  it('flags risk on high flock mortality', () => {
    expect(enterpriseHealth(flock(9)).label).toBe('Risk');
  });
  it('flags watch on moderate flock mortality', () => {
    expect(enterpriseHealth(flock(5)).label).toBe('Watch');
  });
  it('on track for healthy flock', () => {
    expect(enterpriseHealth(flock(2)).label).toBe('On track');
  });
  it('flags risk on high herd mortality', () => {
    expect(enterpriseHealth(herd(9)).label).toBe('Risk');
  });
  it('on track for healthy herd', () => {
    expect(enterpriseHealth(herd(1)).label).toBe('On track');
  });
  it('flags risk on >15% budget overrun', () => {
    expect(enterpriseHealth(crop(120_000), 100_000).label).toBe('Risk');
  });
  it('flags watch on any budget overrun', () => {
    expect(enterpriseHealth(crop(105_000), 100_000).label).toBe('Watch');
  });
  it('on track when under budget', () => {
    expect(enterpriseHealth(crop(90_000), 100_000).label).toBe('On track');
  });
});

describe('tone mappers', () => {
  it('maps lifecycle states', () => {
    expect(lifecycleTone('active')).toBe('success');
    expect(lifecycleTone('abandoned')).toBe('danger');
  });
  it('maps planned-task statuses', () => {
    expect(plannedTaskTone('overdue')).toBe('danger');
    expect(plannedTaskTone('done')).toBe('success');
  });
});
