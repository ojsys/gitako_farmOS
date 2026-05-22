# Sync Protocol

Gitako mobile is offline-first. Devices read/write a local SQLite database via Drift; a sync engine moves changes to and from the Django backend via two endpoints:

- `POST /api/sync/push` — device sends its pending mutations
- `GET  /api/sync/pull?since=N` — device fetches changes since its last cursor

The protocol is intentionally small. Custom-built (PRD §10 Open Question 1) so we own the conflict UX, which is the hardest single product surface in v1.

## Goals

- 5 days offline, 100+ activities, zero data loss on reconnect (PRD M6 acceptance)
- 200 ops in <30s on 3G
- Conflict rate < 0.5%
- Financial transactions are **immutable** post-sync — corrections are reversal entries, never edits

## Core entities

### `ChangeLog`

Append-only ledger of every accepted mutation, per tenant. Carries enough payload to reconstruct the row.

| Field | Type | Notes |
|---|---|---|
| `id` | UUIDv7 | |
| `tenant_id` | UUID | Indexed for fast per-tenant pulls |
| `server_seq` | bigint | Monotonic per-tenant sequence. Pull cursor. |
| `table` | varchar | DB table name |
| `row_id` | UUID | The mutated row's PK |
| `op` | enum | `insert` \| `update` \| `delete` |
| `payload` | jsonb | Full row snapshot (for insert/update) or `{}` (for delete) |
| `actor_user_id` | UUID | Who did the change |
| `device_id` | varchar | Originating device |
| `client_seq` | bigint | Device-local seq at time of change |
| `at` | timestamptz | Server clock |

`server_seq` is allocated by `nextval('changelog_seq_<tenant_id>')` inside the push transaction. For v1 we use a single shared sequence guarded by an advisory lock per tenant — simpler than per-tenant sequences and adequate for the scale.

### `SyncCursor`

| Field | Type |
|---|---|
| `device_id` | varchar |
| `user_id` | UUID |
| `tenant_id` | UUID |
| `last_server_seq_acked` | bigint |
| `last_pull_at` | timestamptz |

## Push

```
POST /api/sync/push
Headers: Authorization: Bearer <jwt>, X-Tenant-Id: <farm-uuid>, X-Device-Id: <stable-device-id>
Body: {
  "ops": [
    {
      "table": "activities_activity",
      "row_id": "0193...e0",
      "op": "update",
      "payload": { ...full row... },
      "client_seq": 142,
      "base_updated_at": "2026-05-22T08:30:00Z"
    }, ...
  ]
}
```

Server semantics for each op:
1. Validate the table is sync-eligible (allow-listed in `SYNC_TABLES`).
2. Validate tenant scope: payload's `tenant_id` matches the request's tenant.
3. Look up the existing row by `(table, id)`:
   - **No existing row, op=insert**: insert.
   - **Existing row, op=update**:
     - If existing `updated_at > base_updated_at` → **conflict**. Return current server payload and the proposed payload to the client; do not apply.
     - Else: apply update.
   - **Existing row, op=delete**: set `deleted_at = now()`.
4. Write a `ChangeLog` row.

Response:
```json
{
  "accepted": [{"row_id": "...", "server_seq": 9183}, ...],
  "conflicts": [{"row_id": "...", "server_payload": {...}, "client_payload": {...}}, ...]
}
```

Idempotency: pushing the same `(row_id, client_seq)` twice is a no-op if already accepted.

## Pull

```
GET /api/sync/pull?since=9100&limit=500
Headers: Authorization, X-Tenant-Id, X-Device-Id
```

Response:
```json
{
  "changes": [
    {"server_seq": 9101, "table": "activities_activity", "row_id": "...", "op": "update", "payload": {...}},
    ...
  ],
  "next_since": 9601,
  "has_more": false
}
```

Client applies in `server_seq` order, idempotently (insert-or-update by PK), respects tombstones (`op=delete` → soft-delete locally).

## Conflict UX (mobile)

- **Non-financial rows** (activities, inventory adjustments): show side-by-side diff, let user pick or merge field-by-field, then push the merged row as a new update.
- **Financial rows** (`finance_transaction`): never merge. Force the user to post a new transaction (e.g. reversal + correction).

## Edge cases

- **Out-of-order client_seq**: server accepts only if newer than what's stored. Older mutations are dropped (already superseded locally).
- **Clock skew**: server clock wins; client `updated_at` is informational. `base_updated_at` in push is what we compare.
- **Large payloads (photos)**: not in the sync log. Use pre-signed S3 upload + reference by key in the row payload.
- **Tenant change mid-sync**: client must finalize cursor for tenant A before switching to tenant B.

## What's NOT in v1

- Vector clocks. Single server_seq is sufficient at our scale.
- Eventual consistency across tenants. Each tenant is its own consistency island.
- Sync of admin/auth rows. Auth and identity are server-authoritative; the device only caches `me`.
