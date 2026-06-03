/**
 * API response types — hand-written to mirror the DRF serializers and the
 * custom dashboard endpoints (cash-position, pnl, planned-tasks, metrics,
 * inventory-summary). These ad-hoc endpoints return plain dicts that the
 * OpenAPI generator can't infer, so we keep a single source of truth here.
 *
 * Money is always integer kobo (NGN x 100). Never floats.
 */

export type Uuid = string;
export type IsoDateTime = string; // e.g. 2026-05-30T10:00:00Z
export type IsoDate = string; // e.g. 2026-05-30

export type FarmRole = 'owner' | 'manager' | 'field_staff' | 'viewer';
export type EnterpriseType = 'crop_cycle' | 'flock' | 'herd' | 'pond' | 'processing_line';
export type HerdSpecies = 'cattle' | 'goat' | 'sheep' | 'pig';
export type PondSpecies = 'catfish' | 'tilapia' | 'other';
export type LifecycleState = 'planned' | 'active' | 'completed' | 'abandoned';
export type AccountType = 'cash' | 'bank' | 'momo' | 'supplier_credit' | 'customer_credit';
export type TransactionKind = 'income' | 'expense' | 'transfer';
export type MovementOp = 'receipt' | 'issue' | 'transfer' | 'adjustment';
export type PartyKind = 'supplier' | 'buyer' | 'vet' | 'officer' | 'financier' | 'other';
export type PlannedTaskStatus = 'done' | 'overdue' | 'pending';

export interface GeoPoint {
  lat: number;
  lng: number;
}

export interface Me {
  id: Uuid;
  phone: string;
  full_name: string;
  email: string | null;
  preferred_language: string;
}

export interface Farm {
  id: Uuid;
  name: string;
  owner: Uuid;
  location: GeoPoint | null;
  boundary: { type: string; coordinates: unknown } | null;
  address_text: string;
  region: string;
  modules_enabled: string[];
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
  role: FarmRole | null;
}

export interface Membership {
  id: Uuid;
  user: Uuid;
  user_phone: string;
  user_name: string;
  farm: Uuid;
  role: FarmRole;
  invited_at: IsoDateTime;
  accepted_at: IsoDateTime | null;
}

export interface Enterprise {
  id: Uuid;
  farm: Uuid;
  tenant_id: Uuid;
  type: EnterpriseType;
  name: string;
  lifecycle_state: LifecycleState;
  start_date: IsoDate | null;
  end_date: IsoDate | null;
  attrs: Record<string, unknown>;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface CropMetrics {
  enterprise_id: Uuid;
  type: 'crop_cycle';
  lifecycle_state: LifecycleState;
  crop: string;
  variety: string;
  planting_date: IsoDate | null;
  area_ha: number;
  harvest_kg: number;
  yield_kg_per_ha: number;
  total_cost_kobo: number;
  gross_revenue_kobo: number;
  gross_margin_kobo: number;
  margin_status: 'actual' | 'projected';
}

export interface FlockMetrics {
  enterprise_id: Uuid;
  type: 'flock';
  lifecycle_state: LifecycleState;
  kind: string;
  batch_id: string;
  stocking_date: IsoDate | null;
  initial_bird_count: number;
  current_count: number;
  mortality_count: number;
  mortality_pct: number;
  total_feed_kg: number;
  latest_avg_weight_g: number;
  total_weight_g: number;
  fcr: number;
  days_on_feed: number;
  projected_market_weight_g: number | null;
  total_cost_kobo: number;
  gross_revenue_kobo: number;
  gross_margin_kobo: number;
  margin_status: 'actual' | 'projected';
}

export interface HerdMetrics {
  enterprise_id: Uuid;
  type: 'herd';
  lifecycle_state: LifecycleState;
  species: HerdSpecies | '';
  breed: string;
  acquisition_date: IsoDate | null;
  initial_herd_size: number;
  current_count: number;
  mortality_count: number;
  mortality_pct: number;
  births_count: number;
  weanings_count: number;
  matings_count: number;
  total_feed_kg: number;
  latest_avg_weight_kg: number;
  avg_daily_gain_kg: number | null;
  days_on_farm: number;
  total_cost_kobo: number;
  gross_revenue_kobo: number;
  gross_margin_kobo: number;
  margin_status: 'actual' | 'projected';
}

export interface PondMetrics {
  enterprise_id: Uuid;
  type: 'pond';
  lifecycle_state: LifecycleState;
  species: PondSpecies | '';
  pond_type: string;
  stocking_date: IsoDate | null;
  initial_fingerling_count: number;
  current_count: number;
  mortality_count: number;
  mortality_pct: number;
  survival_pct: number;
  total_feed_kg: number;
  latest_avg_weight_g: number;
  harvest_kg: number;
  fcr: number;
  days_in_culture: number;
  total_cost_kobo: number;
  gross_revenue_kobo: number;
  gross_margin_kobo: number;
  margin_status: 'actual' | 'projected';
}

export interface ProcessingMetrics {
  enterprise_id: Uuid;
  type: 'processing_line';
  lifecycle_state: LifecycleState;
  process: string;
  input_item: string;
  output_item: string;
  runs_count: number;
  total_input_kg: number;
  total_output_kg: number;
  yield_ratio: number;
  total_cost_kobo: number;
  gross_revenue_kobo: number;
  gross_margin_kobo: number;
  margin_status: 'actual' | 'projected';
}

export type EnterpriseMetrics =
  | CropMetrics
  | FlockMetrics
  | HerdMetrics
  | PondMetrics
  | ProcessingMetrics;

export interface BudgetLine {
  id: string;
  label: string;
  planned_kobo: number;
}

export interface EnterprisePlan {
  enterprise: Uuid;
  tenant_id: Uuid;
  budget_lines: BudgetLine[];
  expected_yield_kg: number | null;
  expected_unit_price_kobo: number | null;
  price_reference: string;
  notes: string;
  locked_at: IsoDateTime | null;
  is_locked: boolean;
  total_budget_kobo: number;
  expected_revenue_kobo: number;
  expected_profit_kobo: number;
  break_even_unit_price_kobo: number | null;
  roi_pct: number | null;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface Activity {
  id: Uuid;
  enterprise: Uuid | null;
  tenant_id: Uuid;
  type: string;
  actor_user: Uuid | null;
  actor_user_phone: string | null;
  performed_by: Uuid | null;
  performed_by_label: string | null;
  occurred_at: IsoDateTime;
  weather: string | null;
  gps_point: GeoPoint | null;
  photo_keys: string[];
  cost_kobo: number;
  notes: string;
  attrs: Record<string, unknown>;
  approved_at: IsoDateTime | null;
  approved_by: Uuid | null;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface Account {
  id: Uuid;
  farm: Uuid;
  tenant_id: Uuid;
  type: AccountType;
  name: string;
  opening_balance_kobo: number;
  currency: string;
  balance_kobo: number;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface Transaction {
  id: Uuid;
  farm: Uuid;
  tenant_id: Uuid;
  account: Uuid | null;
  account_name: string | null;
  kind: TransactionKind;
  amount_kobo: number;
  party: Uuid | null;
  party_name: string | null;
  enterprise: Uuid | null;
  enterprise_name: string | null;
  activity: Uuid | null;
  ref_inventory_movement: Uuid | null;
  receipt_key: string | null;
  posted_at: IsoDateTime;
  reversal_of: Uuid | null;
  transfer_pair_id: Uuid | null;
  description: string;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface CashPosition {
  by_account: Array<{
    account_id: Uuid;
    name: string;
    type: AccountType;
    balance_kobo: number;
  }>;
  total_kobo: number;
}

export interface PnlEnterpriseRow {
  enterprise_id: Uuid;
  name: string;
  type: EnterpriseType;
  in_kobo: number;
  out_kobo: number;
  net_kobo: number;
  status: 'actual' | 'projected';
}

export interface Pnl {
  money_in_kobo: number;
  money_out_kobo: number;
  net_kobo: number;
  by_enterprise: PnlEnterpriseRow[];
}

export interface PlannedTask {
  enterprise_id: Uuid;
  enterprise_name: string;
  enterprise_type: EnterpriseType;
  activity_type: string;
  label: string;
  notes: string;
  target_date: IsoDate;
  status: PlannedTaskStatus;
  source: 'crop_calendar' | 'vaccination_schedule';
}

export interface Store {
  id: Uuid;
  farm: Uuid;
  tenant_id: Uuid;
  name: string;
  location_note: string;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface InventoryItem {
  id: Uuid;
  farm: Uuid;
  tenant_id: Uuid;
  name: string;
  category: string;
  unit: string;
  valuation_method: string;
  reorder_level: number;
  sku: string;
  on_hand: number;
  value_kobo: number;
  is_low_stock: boolean;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface InventoryMovement {
  id: Uuid;
  tenant_id: Uuid;
  item: Uuid;
  store: Uuid;
  op: MovementOp;
  qty: number;
  unit_cost_kobo: number;
  ref_activity: Uuid | null;
  transfer_pair_id: Uuid | null;
  notes: string;
  occurred_at: IsoDateTime;
  item_name: string;
  item_unit: string;
  store_name: string;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface InventorySummary {
  store_count: number;
  item_count: number;
  total_value_kobo: number;
  low_stock_count: number;
}

export type NotificationType =
  | 'calendar_reminder'
  | 'mortality_spike'
  | 'low_stock'
  | 'overdue_activity'
  | 'daily_digest'
  | 'custom';

export interface AppNotification {
  id: Uuid;
  type: NotificationType;
  title: string;
  body: string;
  data: Record<string, unknown>;
  tenant_id: Uuid | null;
  is_read: boolean;
  read_at: IsoDateTime | null;
  channels_sent: string[];
  created_at: IsoDateTime;
}

export interface CopilotReply {
  reply: string;
  used_tools: string[];
  stub?: boolean;
}

export interface Anomaly {
  type: string;
  severity: 'low' | 'medium' | 'high';
  message: string;
  enterprise?: string;
}

export interface CreditScoreComponent {
  score: number;
  factors: Record<string, unknown>;
}

export interface CreditScore {
  farm_id: Uuid;
  score: number;
  band: 'excellent' | 'good' | 'fair' | 'building';
  max_score: number;
  min_score: number;
  components: Record<string, CreditScoreComponent>;
  weights: Record<string, number>;
  computed_at: IsoDateTime;
}

export interface Advisory {
  id: Uuid;
  officer: Uuid | null;
  officer_name: string;
  farm: Uuid;
  farm_name: string;
  title: string;
  body: string;
  severity: 'info' | 'action' | 'urgent';
  created_at: IsoDateTime;
}

export type ListingKind = 'produce' | 'livestock' | 'input' | 'other';

export interface Listing {
  id: Uuid;
  farm: Uuid;
  farm_name: string;
  title: string;
  kind: ListingKind;
  description: string;
  quantity: number | null;
  unit: string;
  price_kobo: number;
  price_naira: number;
  price_is_per_unit: boolean;
  region: string;
  contact_phone: string;
  photo_keys: string[];
  status: 'active' | 'sold' | 'expired';
  image_url?: string;
  verified_seller?: boolean;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}

export interface Party {
  id: Uuid;
  name: string;
  kind: PartyKind;
  contact_json: Record<string, unknown>;
  nin_bvn: string | null;
  created_at: IsoDateTime;
  updated_at: IsoDateTime;
}
