/**
 * Active-farm context. The dashboard is always scoped to one farm (= tenant).
 * Selecting a farm persists the tenant id (read by the axios client) and
 * clears farm-scoped query caches so the UI repopulates for the new farm.
 */
import { useQueryClient } from '@tanstack/react-query';
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';

import { getActiveTenantId, setActiveTenantId } from '../auth/auth';
import { useMemberships } from '../api/hooks';
import type { Membership } from '../api/types';

interface FarmContextValue {
  farmId: string | null;
  memberships: Membership[];
  activeMembership: Membership | null;
  isLoading: boolean;
  setFarm: (farmId: string) => void;
}

const FarmContext = createContext<FarmContextValue | null>(null);

export function FarmProvider({ children }: { children: React.ReactNode }) {
  const qc = useQueryClient();
  const { data: memberships = [], isLoading } = useMemberships();
  const [farmId, setFarmId] = useState<string | null>(getActiveTenantId());

  // Default to the first membership once they load and nothing is selected
  // (or the persisted farm is no longer accessible).
  useEffect(() => {
    if (isLoading || memberships.length === 0) return;
    const stillValid = farmId && memberships.some((m) => m.farm === farmId);
    if (!stillValid) {
      const first = memberships[0].farm;
      setActiveTenantId(first);
      setFarmId(first);
    }
  }, [isLoading, memberships, farmId]);

  const setFarm = useCallback(
    (next: string) => {
      if (next === farmId) return;
      setActiveTenantId(next);
      setFarmId(next);
      // Drop farm-scoped caches; keys embed the tenant so this is belt-and-braces.
      qc.invalidateQueries();
    },
    [farmId, qc],
  );

  const value = useMemo<FarmContextValue>(
    () => ({
      farmId,
      memberships,
      activeMembership: memberships.find((m) => m.farm === farmId) ?? null,
      isLoading,
      setFarm,
    }),
    [farmId, memberships, isLoading, setFarm],
  );

  return <FarmContext.Provider value={value}>{children}</FarmContext.Provider>;
}

export function useFarmContext(): FarmContextValue {
  const ctx = useContext(FarmContext);
  if (!ctx) throw new Error('useFarmContext must be used inside <FarmProvider>');
  return ctx;
}
