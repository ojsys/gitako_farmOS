/**
 * Typed React Query hooks over the Gitako REST API.
 *
 * Tenant scoping: the axios client injects `X-Tenant-Id` from localStorage.
 * Every farm-scoped query key embeds the active tenant id so switching farms
 * refetches cleanly instead of serving another farm's cache.
 */
import { useMutation, useQuery, useQueryClient, type UseQueryOptions } from '@tanstack/react-query';

import { getActiveTenantId } from '../auth/auth';
import { api } from './client';
import type {
  Account,
  Activity,
  Advisory,
  Anomaly,
  AppNotification,
  CashPosition,
  CopilotReply,
  CreditScore,
  Enterprise,
  EnterpriseMetrics,
  Farm,
  InventoryItem,
  InventoryMovement,
  InventorySummary,
  Listing,
  Me,
  Membership,
  Party,
  PlannedTask,
  Pnl,
  Store,
  Transaction,
} from './types';


async function get<T>(url: string, params?: Record<string, unknown>): Promise<T> {
  const { data } = await api.get<T>(url, { params });
  return data;
}

// DRF uses LimitOffsetPagination (PAGE_SIZE 100), so list endpoints return
// `{ count, next, previous, results }`. Unwrap to a bare array; tolerate a raw
// array too (custom endpoints / future un-paginated views).
interface Paginated<T> {
  count: number;
  next: string | null;
  previous: string | null;
  results: T[];
}

async function getList<T>(url: string, params?: Record<string, unknown>): Promise<T[]> {
  const { data } = await api.get<Paginated<T> | T[]>(url, { params });
  if (Array.isArray(data)) return data;
  return data.results ?? [];
}

function tenantKey(): string {
  return getActiveTenantId() ?? 'none';
}

// ---------- Identity / farms (not tenant-scoped) ----------

export function useMe() {
  return useQuery({ queryKey: ['me'], queryFn: () => get<Me>('/api/auth/me') });
}

export function useFarms() {
  return useQuery({ queryKey: ['farms'], queryFn: () => getList<Farm>('/api/farms/') });
}

export function useMemberships() {
  return useQuery({ queryKey: ['memberships'], queryFn: () => getList<Membership>('/api/memberships/') });
}

export function useFarmStaff(farmId: string | null) {
  return useQuery({
    queryKey: ['farm-staff', farmId],
    queryFn: () => getList<Membership>(`/api/farms/${farmId}/staff/`),
    enabled: Boolean(farmId),
  });
}

// ---------- Enterprises ----------

export function useEnterprises() {
  return useQuery({
    queryKey: ['enterprises', tenantKey()],
    queryFn: () => getList<Enterprise>('/api/enterprises/'),
  });
}

export function useEnterprise(id: string | null) {
  return useQuery({
    queryKey: ['enterprise', id],
    queryFn: () => get<Enterprise>(`/api/enterprises/${id}/`),
    enabled: Boolean(id),
  });
}

export function useEnterpriseMetrics(id: string | null) {
  return useQuery({
    queryKey: ['enterprise-metrics', id],
    queryFn: () => get<EnterpriseMetrics>(`/api/enterprises/${id}/metrics/`),
    enabled: Boolean(id),
  });
}

export function useCreateEnterprise() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (data: Partial<Enterprise>) => api.post('/api/enterprises/', data).then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['enterprises'] });
    },
  });
}

export function useUpdateEnterprise() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, ...data }: { id: string } & Partial<Enterprise>) =>
      api.patch(`/api/enterprises/${id}/`, data).then((r) => r.data),
    onSuccess: (_, variables) => {
      qc.invalidateQueries({ queryKey: ['enterprises'] });
      qc.invalidateQueries({ queryKey: ['enterprise', variables.id] });
      qc.invalidateQueries({ queryKey: ['enterprise-metrics', variables.id] });
    },
  });
}

export function useDeleteEnterprise() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => api.delete(`/api/enterprises/${id}/`).then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['enterprises'] });
    },
  });
}

// Custom path() endpoint — no trailing slash.
export function usePlannedTasks(params?: { from?: string; to?: string; enterprise?: string }) {
  return useQuery({
    queryKey: ['planned-tasks', tenantKey(), params ?? {}],
    queryFn: () => get<{ tasks: PlannedTask[] }>('/api/planned-tasks', params),
    select: (d) => d.tasks,
  });
}

// ---------- Activities ----------

export function useActivities(params?: { enterprise?: string }) {
  return useQuery({
    queryKey: ['activities', tenantKey(), params ?? {}],
    queryFn: () => getList<Activity>('/api/activities/', params),
  });
}

// ---------- Finance ----------

export function useAccounts() {
  return useQuery({
    queryKey: ['accounts', tenantKey()],
    queryFn: () => getList<Account>('/api/accounts/'),
  });
}

export function useTransactions(params?: { account?: string; enterprise?: string }) {
  return useQuery({
    queryKey: ['transactions', tenantKey(), params ?? {}],
    queryFn: () => getList<Transaction>('/api/transactions/', params),
  });
}

export function useCashPosition(options?: Partial<UseQueryOptions<CashPosition>>) {
  return useQuery({
    queryKey: ['cash-position', tenantKey()],
    queryFn: () => get<CashPosition>('/api/finance/cash-position'),
    ...options,
  });
}

export function usePnl(params?: { from?: string; to?: string; enterprise?: string }) {
  return useQuery({
    queryKey: ['pnl', tenantKey(), params ?? {}],
    queryFn: () => get<Pnl>('/api/finance/pnl', params),
  });
}

// ---------- Inventory ----------

export function useStores() {
  return useQuery({
    queryKey: ['stores', tenantKey()],
    queryFn: () => getList<Store>('/api/stores/'),
  });
}

export function useInventoryItems() {
  return useQuery({
    queryKey: ['inventory-items', tenantKey()],
    queryFn: () => getList<InventoryItem>('/api/inventory-items/'),
  });
}

export function useInventoryMovements(params?: { item?: string; store?: string }) {
  return useQuery({
    queryKey: ['inventory-movements', tenantKey(), params ?? {}],
    queryFn: () => getList<InventoryMovement>('/api/inventory-movements/', params),
  });
}

export function useInventorySummary() {
  return useQuery({
    queryKey: ['inventory-summary', tenantKey()],
    // ViewSet `list` is exposed at the router root for this basename.
    queryFn: () => get<InventorySummary>('/api/inventory-summary/'),
  });
}

// ---------- Parties / Team ----------

export function useParties() {
  return useQuery({
    queryKey: ['parties', tenantKey()],
    queryFn: () => getList<Party>('/api/parties/'),
  });
}

// ---------- Notifications (per-user inbox, not tenant-scoped) ----------

export function useNotifications(params?: { unread?: boolean }) {
  return useQuery({
    queryKey: ['notifications', params ?? {}],
    queryFn: () =>
      getList<AppNotification>('/api/notifications/', params?.unread ? { unread: 'true' } : undefined),
    refetchInterval: 60_000,
  });
}

export function useUnreadCount() {
  return useQuery({
    queryKey: ['notifications-unread-count'],
    queryFn: () => get<{ unread: number }>('/api/notifications/unread-count/'),
    select: (d) => d.unread,
    refetchInterval: 60_000,
  });
}

export function useMarkAllRead() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: () => api.post('/api/notifications/mark-all-read/').then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['notifications'] });
      qc.invalidateQueries({ queryKey: ['notifications-unread-count'] });
    },
  });
}

export function useMarkNotificationRead() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => api.post(`/api/notifications/${id}/read/`).then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['notifications'] });
      qc.invalidateQueries({ queryKey: ['notifications-unread-count'] });
    },
  });
}

// ---------- Co-Pilot (M12) — custom path() endpoints, no trailing slash ----------

export function useCopilotChat() {
  return useMutation({
    mutationFn: (message: string) =>
      api.post('/api/copilot/chat', { message }).then((r) => r.data as CopilotReply),
  });
}

export function useAnomalies() {
  return useQuery({
    queryKey: ['anomalies', tenantKey()],
    queryFn: () => get<{ anomalies: Anomaly[] }>('/api/copilot/anomalies'),
    select: (d) => d.anomalies,
    refetchInterval: 120_000,
  });
}

// ---------- Marketplace (M13) — cross-tenant browse ----------

export function useListings(params?: { kind?: string; region?: string; q?: string }) {
  return useQuery({
    queryKey: ['listings', params ?? {}],
    queryFn: () => getList<Listing>('/api/marketplace/listings/', params),
  });
}

export function useCreateListing() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (data: Partial<Listing>) => api.post('/api/marketplace/listings/', data).then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['listings'] });
    },
  });
}

export function useDeleteListing() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => api.delete(`/api/marketplace/listings/${id}/`).then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['listings'] });
    },
  });
}

// ---------- Extension advisories (M15) — farmer-facing, tenant-scoped ----------

export function useAdvisories() {
  return useQuery({
    queryKey: ['advisories', tenantKey()],
    queryFn: () => get<{ advisories: Advisory[] }>('/api/extension/advisories'),
    select: (d) => d.advisories,
  });
}

// ---------- Credit score (M16) — tenant-scoped ----------

export function useCreditScore() {
  return useQuery({
    queryKey: ['credit-score', tenantKey()],
    queryFn: () => get<CreditScore>('/api/creditscore/score'),
  });
}

export function useInviteStaff(farmId: string | null) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (body: { phone: string; role: string; full_name?: string }) =>
      api.post(`/api/farms/${farmId}/invite/`, body).then((r) => r.data as Membership),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['farm-staff', farmId] });
    },
  });
}

export function useRemoveStaff(farmId: string | null) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (membershipId: string) =>
      api.delete(`/api/farms/${farmId}/staff/${membershipId}/`).then((r) => r.data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['farm-staff', farmId] });
    },
  });
}
