# Deploying the Gitako backend on cPanel

This guides you through hosting the Django/DRF API on cPanel using **Setup Python
App** (Phusion Passenger). The marketing **website** is separate and static — see
`website/README.md`; you can host it in `public_html` on the same cPanel.

```
yourdomain.com            → website/  (static, public_html)
api.yourdomain.com        → this backend (Python App)
Postgres + PostGIS        → managed DB (external) — see prerequisite below
```

---

## ⚠️ Prerequisite you MUST check first: GeoDjango (GDAL/GEOS + PostGIS)

Gitako stores farm/activity geography with **GeoDjango** — `Farm.location`,
`Farm.boundary`, `Activity.gps_point` are real PostGIS geometry columns
(`backend/apps/farms/models.py`, `apps/activities/models.py`), and the DB engine
is `django.contrib.gis.db.backends.postgis`. That means the host needs:

1. **PostgreSQL + the PostGIS extension** for the database, and
2. **GDAL + GEOS + PROJ** system libraries available to the Python process.

Most **shared** cPanel plans provide neither (MySQL only, no GDAL). So pick one:

| Your cPanel | Path |
|---|---|
| **VPS / Dedicated cPanel (root or install rights)** | Install GDAL/GEOS/PROJ (`yum install gdal geos proj` or via EA‑PHP/CloudLinux), use a PostGIS database. **Recommended for full features.** |
| **Shared cPanel (no GDAL, no Postgres)** | Use a **managed PostGIS DB** (Neon, Supabase, ElephantSQL — all support PostGIS) for #1, but #2 (GDAL) still must exist on the host. If it doesn't, you must run Gitako in **non‑GIS mode** — see *Appendix A*. |

**How to check GDAL on your host** (cPanel → Terminal, or SSH):
```bash
gdalinfo --version        # e.g. "GDAL 3.x" → good
python -c "from ctypes.util import find_library; print(find_library('gdal'))"
```
If both are empty/error, GDAL isn't available → use *Appendix A* or a VPS.

> Don't have a Postgres+PostGIS DB yet? The fastest free option is **Neon**
> (neon.tech): create a project, run `CREATE EXTENSION postgis;` in its SQL editor,
> and copy the connection string into `DATABASE_URL` (use the `postgis://` scheme).

---

## Step 1 — Create the Python application

cPanel → **Setup Python App** → **Create Application**:

- **Python version:** 3.11 or 3.12
- **Application root:** `gitako/backend` (wherever you'll upload this `backend/` dir)
- **Application URL:** a subdomain like `api.yourdomain.com` (create it under Domains first), or a path like `yourdomain.com/api`
- **Application startup file:** `passenger_wsgi.py`
- **Application Entry point:** `application`

Click **Create**. cPanel makes a virtualenv and shows the exact `source …/bin/activate`
command — note it.

## Step 2 — Upload the code

Get the `backend/` folder onto the server into the Application root. Any of:
- **Git** (cPanel → Git Version Control → clone your repo), or
- **SSH:** `git clone … && cp -r repo/backend/* /home/USER/gitako/backend/`, or
- **File Manager:** upload a zip of `backend/` and extract.

Include the new `backend/passenger_wsgi.py` (already in the repo).

## Step 3 — Environment variables

In the Setup Python App screen, add each variable from
[`.env.cpanel.example`](./.env.cpanel.example) under **Environment variables**
(this is cleaner than a `.env` file). At minimum:
`DJANGO_SETTINGS_MODULE`, `SECRET_KEY`, `ALLOWED_HOSTS`, `CORS_ALLOWED_ORIGINS`,
`DATABASE_URL`. Keep `SECURE_SSL_REDIRECT=False` until SSL is live (Step 7), then remove it.

## Step 4 — Install dependencies

cPanel → Terminal (or SSH), then activate the app's virtualenv (the command from Step 1):
```bash
source /home/USER/virtualenv/gitako/backend/3.12/bin/activate
cd /home/USER/gitako/backend
pip install --upgrade pip
pip install -r requirements.txt
```
> If `psycopg[binary]` fails to build, ensure it's the binary wheel (it is, in
> requirements). GDAL is a **system** package — it is *not* pip‑installed here.

## Step 5 — Database migrate

```bash
python manage.py migrate
python manage.py createsuperuser   # optional, for /admin
```
PostGIS note: the first farms/activities migration enables PostGIS features; the
DB user needs rights to use the extension (managed providers pre‑install it — just
ensure `CREATE EXTENSION postgis;` has been run once on that database).

## Step 6 — Collect static files

```bash
python manage.py collectstatic --noinput
```
WhiteNoise (already wired in `gitako/settings/prod.py`) serves these straight from
the app — no Apache alias needed. This powers `/admin` and the DRF browsable API.

## Step 7 — Domain, SSL & restart

1. cPanel → **SSL/TLS Status** → run **AutoSSL** for the API subdomain.
2. Once HTTPS works, remove `SECURE_SSL_REDIRECT=False` (or set `True`) so the app
   forces HTTPS. `SECURE_PROXY_SSL_HEADER` is already set for Passenger.
3. Setup Python App → **Restart**.
4. Smoke test:
   ```bash
   curl -i https://api.yourdomain.com/api/schema/        # OpenAPI (200)
   curl -i https://api.yourdomain.com/admin/login/       # admin (200, styled)
   ```

## Step 8 — Point the apps at the API

- **Mobile:** the API base URL is compile‑time. Rebuild the APK against prod:
  ```bash
  flutter build apk --release --dart-define=API_BASE_URL=https://api.yourdomain.com
  ```
  Then drop the new APK into `website/downloads/gitako.apk`.
- **Web dashboard:** set its API base (Vite env, e.g. `VITE_API_BASE_URL`) and rebuild.
- Make sure each origin is in `CORS_ALLOWED_ORIGINS`.

---

## Background tasks (Celery / Redis)

Notifications and some sync jobs use Celery. Shared cPanel has no long‑running
workers or Redis, so set **`CELERY_TASK_ALWAYS_EAGER=True`** (runs tasks inline on
the web request — fine for low volume). For real async, point `REDIS_URL` at a
managed Redis (e.g. Upstash) and run a worker on a VPS/Always‑On task.

Payments, AI co‑pilot and USSD all default to **stub providers** — the API runs
fully without any third‑party keys until you set `*_PROVIDER` + the matching key.

## After updates / redeploys
```bash
git pull                       # or re‑upload
pip install -r requirements.txt
python manage.py migrate
python manage.py collectstatic --noinput
# Setup Python App → Restart   (or: touch tmp/restart.txt in the app root)
```

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `OSError: ... gdal` / `Could not find the GDAL library` on start | GDAL not on host → install it (VPS) or use **Appendix A**. |
| `django.db.utils.OperationalError: ... type "geometry" does not exist` | DB isn't PostGIS → `CREATE EXTENSION postgis;` or use a PostGIS provider. |
| 500 on every request, blank logs | Check `stderr.log` in the app root; usually a missing env var (`SECRET_KEY`) or bad `DATABASE_URL`. |
| Admin/DRF pages unstyled | Run `collectstatic`; confirm WhiteNoise middleware (it's in `prod.py`). |
| Infinite `https` redirect | SSL not active yet → set `SECURE_SSL_REDIRECT=False`, finish AutoSSL, then re‑enable. |
| CORS errors from the web app | Add its exact origin (scheme+host) to `CORS_ALLOWED_ORIGINS`, restart. |
| Changes not taking effect | Restart the app (Setup Python App → Restart, or `touch tmp/restart.txt`). |

---

## Appendix A — Running on shared cPanel WITHOUT GDAL/PostGIS (non‑GIS mode)

If your host truly can't provide GDAL, Gitako can run on **plain PostgreSQL** by
dropping GeoDjango. This is a code change (not just config) — it swaps the two
geometry columns for `lat`/`lng` floats + a GeoJSON text `boundary`, removes
`django.contrib.gis`, switches the DB engine to `django.db.backends.postgresql`,
and adds a migration. The mobile app already stores location as lat/lng + GeoJSON,
so nothing is lost functionally for v1.

This isn't applied by default because it changes the data model. **If this is your
situation, tell me and I'll implement the non‑GIS branch + migration** so the
backend deploys on a standard shared‑cPanel Python app with a normal Postgres DB.
