import { Navigate, Route, Routes } from 'react-router-dom';

import { RequireAuth } from './auth/RequireAuth';
import { FarmProvider } from './farm/FarmContext';
import { DashboardLayout } from './layouts/DashboardLayout';
import { LoginPage } from './pages/auth/LoginPage';
import { CopilotPage } from './pages/copilot/CopilotPage';
import { MarketplacePage } from './pages/marketplace/MarketplacePage';
import { OperatingOverview } from './pages/dashboard/OperatingOverview';
import { EnterpriseDetail } from './pages/enterprises/EnterpriseDetail';
import { EnterpriseList } from './pages/enterprises/EnterpriseList';
import { InventoryPage } from './pages/inventory/InventoryPage';
import { MoneyPage } from './pages/money/MoneyPage';
import { RecordsPage } from './pages/records/RecordsPage';
import { ReportsPage } from './pages/reports/ReportsPage';
import { TeamPage } from './pages/team/TeamPage';

export function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route
        element={
          <RequireAuth>
            <FarmProvider>
              <DashboardLayout />
            </FarmProvider>
          </RequireAuth>
        }
      >
        <Route path="/" element={<OperatingOverview />} />
        <Route path="/enterprises" element={<EnterpriseList />} />
        <Route path="/enterprises/:id" element={<EnterpriseDetail />} />
        <Route path="/records" element={<RecordsPage />} />
        <Route path="/inventory" element={<InventoryPage />} />
        <Route path="/money" element={<MoneyPage />} />
        <Route path="/team" element={<TeamPage />} />
        <Route path="/reports" element={<ReportsPage />} />
        <Route path="/copilot" element={<CopilotPage />} />
        <Route path="/marketplace" element={<MarketplacePage />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
