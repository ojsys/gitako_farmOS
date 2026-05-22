import { Navigate, Route, Routes } from 'react-router-dom';

import { DashboardLayout } from './layouts/DashboardLayout';
import { LoginPage } from './pages/auth/LoginPage';
import { OperatingOverview } from './pages/dashboard/OperatingOverview';

export function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route element={<DashboardLayout />}>
        <Route path="/" element={<OperatingOverview />} />
        <Route path="/enterprises" element={<Placeholder name="Enterprises" />} />
        <Route path="/records" element={<Placeholder name="Records" />} />
        <Route path="/inventory" element={<Placeholder name="Inventory" />} />
        <Route path="/money" element={<Placeholder name="Money" />} />
        <Route path="/team" element={<Placeholder name="Team" />} />
        <Route path="/reports" element={<Placeholder name="Reports" />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}

function Placeholder({ name }: { name: string }) {
  return (
    <div style={{ padding: 32 }}>
      <h1 style={{ margin: 0 }}>{name}</h1>
      <p style={{ color: 'var(--color-text-secondary)' }}>
        Coming with the {name.toLowerCase()} feature work.
      </p>
    </div>
  );
}
