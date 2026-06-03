/** Token storage + helpers shared by the axios client and the auth guard. */

const ACCESS_KEY = 'access_token';
const REFRESH_KEY = 'refresh_token';
const TENANT_KEY = 'tenant_id';

export function getAccessToken(): string | null {
  return localStorage.getItem(ACCESS_KEY);
}

export function getRefreshToken(): string | null {
  return localStorage.getItem(REFRESH_KEY);
}

export function setTokens(access: string, refresh?: string): void {
  localStorage.setItem(ACCESS_KEY, access);
  if (refresh) localStorage.setItem(REFRESH_KEY, refresh);
}

export function clearSession(): void {
  localStorage.removeItem(ACCESS_KEY);
  localStorage.removeItem(REFRESH_KEY);
  localStorage.removeItem(TENANT_KEY);
}

export function isAuthenticated(): boolean {
  return Boolean(getAccessToken());
}

export function getActiveTenantId(): string | null {
  return localStorage.getItem(TENANT_KEY);
}

export function setActiveTenantId(tenantId: string): void {
  localStorage.setItem(TENANT_KEY, tenantId);
}
