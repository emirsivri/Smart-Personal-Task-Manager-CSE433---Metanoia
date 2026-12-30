# SPTM REST API, Security & Synchronization Specification

Derived from **SDD v1.1 Sections 3.5, 3.6, 3.7, 4** and `SDD_diagrams/sync.puml`.

---

## 1. Authentication & Security (FR-9, DG-2)

### Endpoints (`ServerAPI::AuthController`)
| Method & Path | Auth | Request Body | Response |
|---|---|---|---|
| `POST /auth/register` | Public | `{ name, email, password }` | `201` `{ user, accessToken, refreshToken }` |
| `POST /auth/login` | Public | `{ email, password }` | `200` `{ user, accessToken, refreshToken }` |
| `POST /auth/google` | Public | `{ idToken }` | `200` `{ user, accessToken, refreshToken }` |
| `POST /auth/refresh` | Public | `{ refreshToken }` | `200` `{ accessToken, refreshToken }` (rotated) |
| `POST /auth/logout` | Bearer JWT | `{ refreshToken }` | `204 No Content` (revokes refresh token) |

### Security Rules
- **Password hashing**: Argon2id on server; client never persists raw password.
- **Brute-force lockout**: 5 failed login attempts within 15 minutes locks login for that account for 15 minutes (`423 Locked` or `429 Too Many Requests`).
- **Tokens**:
  - Signed JWT access token: **15-minute** TTL, carries `sub = userId` and `role = USER`.
  - Refresh token: **30-day** TTL, rotated on every `/auth/refresh` call, stored on server only as a hash (`refresh_token.token_hash`).
  - Stored on client strictly in `SecureKeyStore`.
- **Google OIDC**: Client fetches Google ID token; `GoogleIdentityVerifier` validates signature, audience (`SPTM_GOOGLE_CLIENT_ID`), and expiry before creating/linking account.
- **RBAC & Owner Isolation**:
  - Every `/sync/*` endpoint extracts `userId` exclusively from the validated JWT `sub` claim and scopes **every** query/write with `owner_id = userId`.
  - Roles: `Visitor` (auth endpoints only), `User` (own records only), `SystemAdministrator` (server ops only; cannot read encrypted personal text).
- **Envelope Encryption (`KeyProvider` interface)**:
  - Production: Cloud KMS wraps/unwraps per-user AES-256 data keys.
  - Local/Dev profile (`spring.profiles.active=dev`): Local AES key provider backed by `SPTM_MASTER_KEY_BASE64` from `.env` (same interface, zero code changes in services).

---

## 2. Synchronization Protocol (`ServerAPI::SyncController`)

### Endpoints
| Method & Path | Auth | Request / Query | Response |
|---|---|---|---|
| `POST /sync/push` | Bearer JWT | `{ changes: [ { changeId, tableName, recordId, operation, baseVersion, updatedAt, payload } ] }` | `200` `{ acceptedIds: [changeId], serverVersion: long, conflicts: [ { changeId, tableName, recordId, serverRecord } ] }` |
| `GET /sync/pull?since={version}` | Bearer JWT | `since` (long, default `0`) | `200` `{ serverVersion: long, fullResyncRequired: bool, changes: [ { tableName, recordId, version, deleted, updatedAt, payload } ] }` |

### Exact `SyncEngine.syncNow()` Flow (`sync.puml`)
1. Acquire in-process sync lock (coalesce concurrent triggers into one follow-up run).
2. Read ordered pending entries from `ChangeLog.pending()`.
3. If non-empty, call `POST /sync/push` with `changes`.
   - **On `200 OK`**:
     - Server processes the batch in **one DB transaction** with row-level version checks:
       - If `changeId` already exists in `processed_change` → idempotent accept (ignore duplicate).
       - If `baseVersion == currentServerRowVersion` (or new record) → accept, assign next monotonic per-user `serverVersion`, upsert/tombstone.
       - Otherwise → reject as conflict and include current `serverRecord`.
     - Client calls `ChangeLog.markSent(acceptedIds)`.
   - **On `401 Unauthorized`**: call `ApiClient.refreshToken()` once and repeat the run once. If refresh fails → transition client to `SignedOut` (`LoginView`), keeping local DB intact.
   - **On timeout (10 s) or `5xx`**: keep outbox untouched, report offline/error status to Dashboard, schedule exponential backoff retry (max 15 min).
4. Call `GET /sync/pull?since={sync_state.last_server_version}`.
   - If device was offline > 30 days (tombstones purged), server sets `fullResyncRequired = true` and returns full active dataset.
5. For each conflict returned by push, invoke `RecordConflictResolver.resolve(local, remote)`:
   - **Standard records**: Last-Writer-Wins (LWW) on UTC `updated_at`.
     - If remote wins: remove local change from outbox and record notice in sync status (no silent data loss).
     - If local wins: `ChangeLog.rebase(ids, serverVersion)` and call `scheduleSync()` to push the rebased record.
   - **`MissionStatementVersion` conflicts**: **Neither edit is lost.** Both versions are preserved; the second version reaching the server is assigned the next free `version_no`, and the later `created_at` becomes `current_version`.
   - **Duplicate `Context` names created offline**: Client merges contexts with identical names after pull and reassigns tasks to the context that reached the server first.
6. Apply remote changes atomically via `LocalDatabase.applyRemote(changes)` (updating `sync_state.last_server_version` and `last_sync_at` in the same transaction).
7. Reschedule local notifications (converted from UTC to device local timezone).
8. Release sync lock and return `SyncResult`.

---

## 3. Error & Boundary Handling Matrix (SDD Section 3.7.3)

| Failure | Client Behavior |
|---|---|
| Server unreachable / HTTP 5xx / 10 s timeout | Continue offline; keep outbox; exponential backoff up to 15 min; display status badge on Dashboard. |
| Access token expired (HTTP 401) | Silent refresh; if refresh token invalid/revoked → `LoginView`, keep local data. |
| External calendar unreachable | Report sync failure (UC-5 2a); keep `pending_change = true` on local appointments. |
| OS calendar or notification permission denied | Disable that specific feature with clear explanation; rest of app keeps working. |
| Local DB corrupted or SQLCipher key lost | Enter `Recovering` state; rebuild DB from server copy once reachable (prompt login if session also lost); inform user about any unsent local changes. |
| Crash mid-sync | Atomic SQLite transactions + server `change_id` idempotency guarantee safe retry on next start. |
