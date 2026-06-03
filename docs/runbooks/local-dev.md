# Local development

## One-time setup

1. Install Docker Desktop (or Colima) and `git`.
2. Copy the env file:
   ```bash
   cp infra/compose/.env.example infra/compose/.env
   ```
3. Build and start the stack:
   ```bash
   docker compose -f infra/compose/docker-compose.yml up -d --build
   ```
4. Apply migrations:
   ```bash
   docker compose -f infra/compose/docker-compose.yml exec backend python manage.py migrate
   ```
5. Create a superuser (optional, for Django admin):
   ```bash
   docker compose -f infra/compose/docker-compose.yml exec backend python manage.py createsuperuser
   ```

## Day-to-day

- Backend: http://localhost:8000 — auto-reloads on file change (volume-mounted)
- API docs (OpenAPI/Swagger): http://localhost:8000/api/schema/swagger-ui/
- Postgres: `localhost:5432` (user `gitako`, db `gitako`)
- Redis: `localhost:6379`
- Worker logs: `docker compose -f infra/compose/docker-compose.yml logs -f worker`

## Running tests

```bash
docker compose -f infra/compose/docker-compose.yml exec backend pytest
```

## Mobile

Run against the local backend by pointing Flutter's `API_BASE_URL` at `http://10.0.2.2:8000` (Android emulator) or your machine's LAN IP (physical device). See `mobile/README.md`.

## Web

```bash
cd web && npm install && npm run dev
```

Web hits the backend at `http://localhost:8000` by default.

## Stopping / cleaning

```bash
docker compose -f infra/compose/docker-compose.yml down            # stop
docker compose -f infra/compose/docker-compose.yml down -v          # stop + wipe volumes
```

## OTP in dev

Termii is **not** wired in dev — OTP codes are logged to the backend console. Tail the logs:

```bash
docker compose -f infra/compose/docker-compose.yml logs -f backend | grep OTP
```

## Notifications & reminders (M8)

The notification engine runs as Celery tasks scheduled by beat (django-celery-beat,
DatabaseScheduler). After migrating, register the schedules once:

```bash
docker compose -f infra/compose/docker-compose.yml exec backend python manage.py seed_periodic_tasks
```

Cadence: calendar reminders (daily 06:00), threshold alerts — mortality / low
stock / overdue (hourly), daily digest (hourly; the engine filters by each
user's chosen hour).

**Delivery: in-app + SMS only — there is no push service** (no Firebase/FCM).
Clients surface new notifications by polling the in-app feed (web bell refreshes
on an interval; the mobile bell polls every 60s and on app resume). SMS fires
only for critical rules (mortality spike):

- **SMS** — `SMS_PROVIDER=termii` + `TERMII_API_KEY` for real sends; **console
  by default in dev** (logged, like OTP).

Trigger a run manually for testing:

```bash
docker compose -f infra/compose/docker-compose.yml exec backend \
  python manage.py shell -c "from apps.notifications import engine; print(engine.run_threshold_alerts(), engine.run_calendar_reminders())"
```

## AI Co-Pilot (M12)

Conversational Q&A, photo disease diagnostics, and anomaly detection at
`/api/copilot/{chat,diagnose,anomalies}`. **Provider is console-stub by default**
(deterministic, no key, runs over real farm data). To enable real Claude:

```
LLM_PROVIDER=claude
ANTHROPIC_API_KEY=sk-ant-...
# optional: ANTHROPIC_MODEL=claude-opus-4-8  (default)
```

Rebuild the backend image so `anthropic` installs (`docker compose ... up -d --build backend`).

## Partner API (M14)

External partners (banks, insurers, suppliers) read farm data via API key,
gated by per-farm consent. Mint a key (printed once):

```bash
docker compose -f infra/compose/docker-compose.yml exec backend \
  python manage.py create_api_key --partner "Sterling MFI" --create-partner --label prod
```

Partners call `/api/partners/v1/...` with `Authorization: Api-Key <key>`. Farmers
grant/revoke via `POST/DELETE /api/partners/consent` (owner/manager, tenant-scoped).
Every partner read is written to `PartnerAuditEntry`.

## Payments (M17 escrow + M18 finance)

Escrow and loan disbursement move money through a shared provider seam. **Stub by
default** — deterministic, always-succeeds, no real money. To use Paystack:

```
PAYMENT_PROVIDER=paystack
PAYSTACK_SECRET_KEY=sk_test_...
```

M17 escrow lifecycle: offer → accept → fund → deliver → QA → release (or refund).
M18 loan lifecycle: apply → submit (snapshots M16 credit score) → offer → accept →
disburse → repay. Repaid loans feed the M16 repayment-history component.

## USSD (M19)

Feature-phone access at `POST /api/ussd/gateway` (telco-agnostic; accepts
`phoneNumber` + `text`, replies with `CON`/`END`). Point your aggregator
(Africa's Talking / Termii) short-code webhook at it. The engine acts only for a
`phoneNumber` that maps to a registered Gitako user; secure the endpoint with the
gateway's shared-secret/IP allowlist in production.

## Developer App Store (M20)

Third-party modules at `/api/devstore/modules` (browse) and `/api/devstore/installs`
(install/uninstall). Paid installs split revenue (`revenue_share_pct` to Gitako)
and charge through the payments seam. Module publishing is admin/partner-side.
