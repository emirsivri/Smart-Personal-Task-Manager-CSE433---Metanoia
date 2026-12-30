# SPTM Persistent Data & Database Schema Specification

Derived from **SDD v1.1 Section 3.4 & 3.5.2**.

---

## 1. Storage Strategy

- **Client (`LocalStorage`)**: Embedded SQLite + **SQLCipher** (AES-256 full-file encryption, WAL mode enabled). Encryption key (256-bit random) generated on `FirstRun` and stored solely in `PlatformServices::SecureKeyStore`.
- **Server (`ServerPersistence`)**: **PostgreSQL 16** managed with versioned Flyway migrations.
- **Shared logical schema**: All synchronized tables share the same logical structure on client and server so sync payloads need no complex object-relational remapping.
- **Common sync columns** on every synchronized table:
  - `id UUID PRIMARY KEY` (generated client-side so offline creation never collides)
  - `owner_id UUID NOT NULL` (references `user_account.id`)
  - `updated_at TIMESTAMP WITH TIME ZONE NOT NULL` (UTC)
  - `version BIGINT NOT NULL DEFAULT 0` (per-user monotonically increasing server version)
  - `deleted BOOLEAN NOT NULL DEFAULT FALSE` (tombstone flag; server purges tombstones after 30 days)

---

## 2. Synchronized Tables (Client SQLite + Server PostgreSQL)

### `user_account`
| Column | Type | Notes / Constraints |
|---|---|---|
| `id` | `UUID PK` | |
| `name` | `TEXT NOT NULL` | |
| `email` | `TEXT NOT NULL UNIQUE` | Lowercased |
| `password_hash` | `TEXT` | **Server-only** (Argon2id); nullable for Google-only accounts |
| `auth_provider` | `TEXT NOT NULL` | `'LOCAL'` or `'GOOGLE'` |
| `failed_login_attempts` | `INT DEFAULT 0` | **Server-only** (lockout tracking: 5 fails / 15 min) |
| `locked_until` | `TIMESTAMPTZ` | **Server-only** |
| `encrypted_data_key` | `BYTEA` | **Server-only** (per-user AES-256 key wrapped by KMS master key) |
| `weekly_review_day` | `TEXT NOT NULL` | `Monday`..`Sunday` (default `Sunday`) |
| `weekly_review_time` | `TEXT NOT NULL` | `HH:MM` (default `19:00`) |
| `review_reminder_enabled` | `BOOLEAN NOT NULL DEFAULT TRUE` | |
| `last_review_at` | `TIMESTAMPTZ` | Nullable |
| `updated_at`, `version`, `deleted` | sync cols | |

### `mission_statement`
| Column | Type | Notes / Constraints |
|---|---|---|
| `id` | `UUID PK` | **Equals `owner_id`** so at most one Mission Statement exists per user even when created offline on two devices |
| `owner_id` | `UUID NOT NULL UNIQUE` | FK -> `user_account(id)` |
| `current_version` | `INT NOT NULL` | `>= 1` |
| `last_updated` | `TIMESTAMPTZ NOT NULL` | UTC |
| `updated_at`, `version`, `deleted` | sync cols | |

### `mission_statement_version`
| Column | Type | Notes / Constraints |
|---|---|---|
| `id` | `UUID PK` | |
| `owner_id` | `UUID NOT NULL` | |
| `mission_statement_id` | `UUID NOT NULL` | FK -> `mission_statement(id)` |
| `version_no` | `INT NOT NULL` | `UNIQUE (mission_statement_id, version_no)`; server renumbers concurrent duplicates |
| `text` | `TEXT NOT NULL` | **Column-encrypted on server** (AES-256-GCM) |
| `created_at` | `TIMESTAMPTZ NOT NULL` | UTC |
| `updated_at`, `version`, `deleted` | sync cols | |

### `focus_area`
| Column | Type | Notes / Constraints |
|---|---|---|
| `id` | `UUID PK` | |
| `owner_id` | `UUID NOT NULL` | |
| `mission_statement_id` | `UUID NOT NULL` | FK -> `mission_statement(id)` |
| `name` | `TEXT NOT NULL` | **Column-encrypted on server** |
| `description` | `TEXT NOT NULL DEFAULT ''` | **Column-encrypted on server** |
| `updated_at`, `version`, `deleted` | sync cols | `ON DELETE RESTRICT` when tasks reference it |

### `task`
| Column | Type | Notes / Constraints |
|---|---|---|
| `id` | `UUID PK` | |
| `owner_id` | `UUID NOT NULL` | |
| `title` | `TEXT NOT NULL` | Non-empty; **column-encrypted on server** |
| `description` | `TEXT NOT NULL DEFAULT ''` | **Column-encrypted on server** |
| `due_date` | `TIMESTAMPTZ` | Nullable, UTC |
| `location` | `TEXT` | Nullable; **column-encrypted on server** |
| `priority` | `TEXT NOT NULL` | `'High'`, `'Medium'`, `'Low'` |
| `status` | `TEXT NOT NULL` | `'NotStarted'`, `'InProgress'`, `'Completed'`, `'Deferred'` |
| `quadrant` | `TEXT` | Nullable: `'Q1'`, `'Q2'`, `'Q3'`, `'Q4'` |
| `next_action` | `BOOLEAN NOT NULL DEFAULT FALSE` | |
| `archived` | `BOOLEAN NOT NULL DEFAULT FALSE` | `CHECK (NOT archived OR status = 'Completed')` |
| `mission_statement_id` | `UUID` | FK -> `mission_statement(id)` |
| `focus_area_id` | `UUID` | FK -> `focus_area(id)` |
| `source_appointment_ref` | `TEXT` | Nullable (`external_id` or local Appointment id) |
| `updated_at`, `version`, `deleted` | sync cols | |

**Required table-level `CHECK` constraints on `task`:**
1. XOR linkage: `(mission_statement_id IS NOT NULL AND focus_area_id IS NULL) OR (mission_statement_id IS NULL AND focus_area_id IS NOT NULL)`
2. Archive guard: `(archived = FALSE OR status = 'Completed')`

### `subtask`
- `id UUID PK`, `owner_id UUID NOT NULL`, `task_id UUID NOT NULL` (FK -> `task(id) ON DELETE CASCADE`), `title TEXT NOT NULL` (**encrypted on server**), `status TEXT NOT NULL`, `position INT NOT NULL DEFAULT 0`, sync cols.
- When parent `task` is tombstoned, child `subtask` rows are tombstoned in the same transaction.

### `checklist_item`
- `id UUID PK`, `owner_id UUID NOT NULL`, `task_id UUID NOT NULL` (FK -> `task(id) ON DELETE CASCADE`), `text TEXT NOT NULL` (**encrypted on server**), `done BOOLEAN NOT NULL DEFAULT FALSE`, `position INT NOT NULL DEFAULT 0`, sync cols.

### `context` & `task_context`
- `context`: `id UUID PK`, `owner_id UUID NOT NULL`, `name TEXT NOT NULL` (**encrypted on server**; uniqueness checked on device per user), sync cols.
- `task_context`: `task_id UUID NOT NULL`, `context_id UUID NOT NULL`, `owner_id UUID NOT NULL`, `updated_at`, `version`, `deleted`, `PRIMARY KEY (task_id, context_id)`.

### `inbox_item`
- `id UUID PK`, `owner_id UUID NOT NULL`, `text TEXT NOT NULL` (**encrypted on server**), `captured_on TIMESTAMPTZ NOT NULL`, `processed BOOLEAN NOT NULL DEFAULT FALSE`, sync cols.

### `deadline_representation`
- `id UUID PK`, `owner_id UUID NOT NULL`, `task_id UUID NOT NULL UNIQUE` (FK -> `task(id) ON DELETE CASCADE`), `due_date_time TIMESTAMPTZ NOT NULL`, `external_id TEXT NOT NULL`, `last_synchronized TIMESTAMPTZ NOT NULL`, sync cols.
- Exists only while deadline synchronization is enabled for that `Task`.

### `time_spent_entry`
- `id UUID PK`, `owner_id UUID NOT NULL`, `task_id UUID NOT NULL` (FK -> `task(id) ON DELETE CASCADE`), `date DATE NOT NULL`, `duration_minutes INT NOT NULL CHECK (duration_minutes > 0)`, sync cols.

---

## 3. Client-Only Tables (SQLite Only — Never Sent to Server)

### `appointment`
- `id UUID PK`, `owner_id UUID NOT NULL`, `external_id TEXT`, `calendar_id TEXT`, `title TEXT NOT NULL`, `start TIMESTAMPTZ NOT NULL`, `end TIMESTAMPTZ NOT NULL`, `location TEXT`, `notes TEXT`, `pending_change BOOLEAN NOT NULL DEFAULT FALSE`, `deleted BOOLEAN NOT NULL DEFAULT FALSE`, `updated_at TIMESTAMPTZ NOT NULL`.
- **Privacy rule (DG-2, DG-8):** Appointments stay strictly on device and in the OS/External Calendar System.

### `change_log` (Outbox)
- `seq INTEGER PRIMARY KEY AUTOINCREMENT`
- `change_id TEXT NOT NULL UNIQUE` (UUID for idempotent server push)
- `table_name TEXT NOT NULL`
- `record_id TEXT NOT NULL`
- `operation TEXT NOT NULL` (`'UPSERT'` | `'DELETE'`)
- `payload TEXT NOT NULL` (JSON snapshot)
- `base_version INTEGER NOT NULL`
- `created_at TEXT NOT NULL` (UTC ISO-8601)
- **Atomicity rule:** Every repository write MUST insert into `change_log` in the **same SQLite transaction** as the entity mutation.

### `sync_state` (Single Row)
- `id INTEGER PRIMARY KEY CHECK (id = 1)`
- `last_server_version INTEGER NOT NULL DEFAULT 0`
- `last_sync_at TEXT` (UTC ISO-8601)

---

## 4. Server-Only Tables (PostgreSQL Only)

### `refresh_token`
- `id UUID PK`, `user_id UUID NOT NULL` (FK -> `user_account(id)`), `token_hash TEXT NOT NULL UNIQUE` (SHA-256 hash; plaintext never stored), `expires_at TIMESTAMPTZ NOT NULL`, `revoked BOOLEAN NOT NULL DEFAULT FALSE`, `created_at TIMESTAMPTZ NOT NULL`.

### `processed_change` (Idempotency Log)
- `change_id UUID PRIMARY KEY`, `user_id UUID NOT NULL`, `applied_version BIGINT NOT NULL`, `processed_at TIMESTAMPTZ NOT NULL`.
- Guarantees idempotent `/sync/push` retries after network drops or crashes.

---

## 5. Server Column Encryption Summary (SDD 3.5.2)

Encrypted with **AES-256-GCM** using each user's per-user data key (wrapped by the KMS master key):
- `mission_statement_version.text`
- `focus_area.name`, `focus_area.description`
- `task.title`, `task.description`, `task.location`
- `subtask.title`
- `checklist_item.text`
- `context.name`
- `inbox_item.text`

Non-text operational metadata (`due_date`, `priority`, `status`, `quadrant`, `duration_minutes`, timestamps, UUIDs) remains unencrypted at the column level (protected by DB storage encryption) so server integrity checks and indexing work cleanly.
