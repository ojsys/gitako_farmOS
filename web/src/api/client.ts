import axios, { AxiosError, type InternalAxiosRequestConfig } from 'axios';

import {
  clearSession,
  getAccessToken,
  getActiveTenantId,
  getRefreshToken,
  setTokens,
} from '../auth/auth';

const baseURL = (import.meta as unknown as { env?: { VITE_API_URL?: string } }).env?.VITE_API_URL ?? '';

export const api = axios.create({ baseURL, timeout: 15000 });

api.interceptors.request.use((config) => {
  const token = getAccessToken();
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  const tenant = getActiveTenantId();
  if (tenant) {
    config.headers['X-Tenant-Id'] = tenant;
  }
  return config;
});

// --- 401 → refresh-once → retry, else bounce to /login -----------------------

let refreshing: Promise<string | null> | null = null;

async function refreshAccessToken(): Promise<string | null> {
  const refresh = getRefreshToken();
  if (!refresh) return null;
  try {
    // Bare axios so we don't recurse through this interceptor.
    const { data } = await axios.post(`${baseURL}/api/auth/token/refresh`, { refresh });
    setTokens(data.access);
    return data.access as string;
  } catch {
    return null;
  }
}

api.interceptors.response.use(
  (res) => res,
  async (error: AxiosError) => {
    const original = error.config as (InternalAxiosRequestConfig & { _retried?: boolean }) | undefined;
    const status = error.response?.status;

    if (status === 401 && original && !original._retried) {
      original._retried = true;
      refreshing = refreshing ?? refreshAccessToken();
      const newToken = await refreshing;
      refreshing = null;
      if (newToken) {
        original.headers.Authorization = `Bearer ${newToken}`;
        return api(original);
      }
      // Refresh failed — session is dead.
      clearSession();
      if (window.location.pathname !== '/login') {
        window.location.assign('/login');
      }
    }
    return Promise.reject(error);
  },
);
