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
