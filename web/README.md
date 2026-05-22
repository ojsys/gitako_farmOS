# Gitako Web

React + TypeScript + Vite dashboard for Gitako Farm OS.

Read-mostly views for owners and managers; full CRUD comes via the mobile app in Phase 1.

## Setup

```bash
npm install
npm run dev
```

Connects to the local Django backend at http://localhost:8000 via the Vite proxy.
Override with `VITE_API_URL=http://staging.api.gitako.farm npm run dev`.

## Layout

- `src/pages/` — route components (`auth/`, `dashboard/`, …)
- `src/layouts/DashboardLayout.tsx` — top bar + left rail chrome
- `src/design/tokens.css` — color/spacing/radius variables (mirror of `mobile/lib/core/theme.dart`)
- `src/api/client.ts` — Axios instance with JWT + tenant headers
- `src/api/generated.ts` — generated from `shared/openapi.yaml` (run `npm run gen:api`)

## Scripts

- `npm run dev` — Vite dev server (regenerates OpenAPI types first)
- `npm run build` — type-check + production build
- `npm run test` — vitest unit tests
- `npm run lint` — ESLint
- `npm run type-check` — `tsc --noEmit`
