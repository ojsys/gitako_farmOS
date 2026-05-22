# Gitako Mobile

Flutter app for Gitako Farm OS — Android first (iOS PWA fallback later).

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates Drift code
```

## Run

```bash
flutter run
```

Against a local Django backend, point the app at `http://10.0.2.2:8000` (Android emulator default):

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

On a physical device, use your machine's LAN IP.

## Layout

- `lib/core/` — theme, router, config
- `lib/data/local/` — Drift SQLite schema + DAOs
- `lib/data/remote/` — Dio client + generated API client (from `shared/openapi.yaml`)
- `lib/data/sync/` — outbox queue, push/pull engine, conflict resolver
- `lib/features/` — feature modules (onboarding, home, activities, …)
- `lib/shared/` — shared widgets, formatters

## Codegen

After editing Drift tables, Riverpod-generated providers, or Freezed classes:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Phase 1 acceptance bar

- Cold start < 3s on Tecno Spark 10C
- APK < 30 MB
- 5 days offline with 100+ activities synced intact on reconnect
- Voice input for activity logging (English at launch)
