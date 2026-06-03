import { Navigate, useLocation } from 'react-router-dom';

import { isAuthenticated } from './auth';

/** Gate for the dashboard shell — bounce to /login when there's no session. */
export function RequireAuth({ children }: { children: React.ReactNode }) {
  const location = useLocation();
  if (!isAuthenticated()) {
    return <Navigate to="/login" replace state={{ from: location }} />;
  }
  return <>{children}</>;
}
