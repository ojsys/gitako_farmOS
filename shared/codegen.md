# Client codegen

`shared/openapi.yaml` is the source of truth for the API contract. Clients are generated from it; the Django backend's drf-spectacular output is verified against it in CI.

## Mobile (Dart)

We use [openapi-generator](https://openapi-generator.tech/) via Docker so no global install is required.

```bash
# Run from repo root
docker run --rm \
  -v "$PWD:/local" openapitools/openapi-generator-cli:v7.10.0 generate \
    -i /local/shared/openapi.yaml \
    -g dart-dio \
    -o /local/mobile/lib/data/remote/generated \
    --additional-properties=pubName=gitako_api,useEnumExtension=true,nullableFields=true
```

Then in `mobile/`:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Web (TypeScript)

```bash
cd web
npx openapi-typescript ../shared/openapi.yaml -o src/api/generated.ts
```

(That command runs as a `predev` / `prebuild` npm script — see `web/package.json`.)

## Verify backend matches spec

```bash
cd backend
python manage.py spectacular --file /tmp/backend.openapi.json
# CI then diffs that against shared/openapi.yaml (transformed to JSON)
```

When the backend changes the contract, regenerate `shared/openapi.yaml` from drf-spectacular (`python manage.py spectacular --file ../shared/openapi.yaml`) and commit alongside the backend change. The hand-edited intro/description stays at the top via a header file we merge in — see `infra/deploy/openapi-merge.py` (TODO).

## Linting the spec

```bash
docker run --rm -v "$PWD:/spec" redocly/cli:latest lint /spec/shared/openapi.yaml
```
