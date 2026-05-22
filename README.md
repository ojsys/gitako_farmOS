# Gitako Farm OS

The operational substrate for African farms — a modular platform for managing farm operations, finances, inventory, people, and assets. Offline-first mobile, ecosystem-partner extensible.

This repo contains the Phase 1 implementation (modules M1–M8): farm setup, crops, poultry, inventory, finance, mobile, web dashboard, notifications.

## Layout

```
backend/   Django + DRF + PostgreSQL/PostGIS + Celery/Redis
mobile/    Flutter (Android first, offline-first) with Drift SQLite
web/       React + TypeScript + Vite (read-mostly dashboard)
shared/    OpenAPI spec, design tokens, i18n keys
infra/     Docker, compose, deploy scripts
docs/      Architecture, sync protocol, runbooks
```

Design reference (not code): `screens_download/`, `screenshots/`, `src/` (React-via-CDN UI sketches), `gitako-prd.md.pdf`, `gitako-concept-note.md.pdf`.

## Quickstart

```bash
# Local dev stack (Postgres+PostGIS, Redis, backend)
cd infra/compose
cp .env.example .env
docker compose up -d

# Backend
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver

# Mobile
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run

# Web
cd web
npm install
npm run dev
```

See `docs/architecture.md` for the full picture and `docs/sync-protocol.md` for the offline-sync protocol.

## Phase 1 acceptance gates

1. Maize farmer plants 5 ha, logs 12 activities, records a harvest, sees per-ha cost/yield/margin.
2. Poultry farmer stocks 1,000 day-olds, logs daily feed + mortality, sells 950 birds, sees FCR + margin.
3. Field worker offline for 5 days logs 100+ activities; all sync intact on reconnect.
4. Cold start <3s on Tecno Spark 10C; APK <30 MB.

See `docs/runbooks/acceptance.md` for the full QA matrix.
