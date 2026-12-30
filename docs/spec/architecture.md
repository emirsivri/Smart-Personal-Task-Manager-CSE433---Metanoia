# SPTM System Architecture Specification

Derived from **SDD v1.1** (`docs/deliverables/CSE443_METANOIA_SPTM_SDD_v1.1.pdf`) and `SDD_diagrams.zip` (`arch.dot`, `deploy.dot`, `states.dot`).

---

## 1. Architectural Style & Design Goals

SPTM uses an **offline-first client–server architecture**:
- **SPTM App (`client/`)**: Single Flutter (Dart) codebase targeting Android 10+, iOS 16+, Windows 10+, macOS 13+, and Linux. Holds all business logic and a full encrypted SQLite (SQLCipher) replica so every use case except cloud sync works offline.
- **SPTM Sync Server (`server/`)**: Stateless Spring Boot (JVM 21) REST service backed by PostgreSQL 16. Propagates changes between a user's devices and enforces authentication/encryption. Does **not** store calendar appointment content.
- **External Calendar System**: Accessed on-device through OS calendar APIs (Android Calendar Provider, Apple EventKit, Windows Appointments) wrapped by `PlatformServices::CalendarAdapter`.

### Measurable Design Goals (DG-1 – DG-8)
| ID | Goal | Target |
|---|---|---|
| DG-1 | Offline availability | UC-1–UC-4, UC-6, UC-7 work fully offline; outbox queues changes until sync. |
| DG-2 | Privacy & security | AES-256 SQLCipher on device, AES-256-GCM column encryption on server, TLS 1.3 in transit, owner-only access (`owner_id` from JWT). |
| DG-3 | Responsiveness | Local CRUD visible < 200 ms (up to 5,000 tasks); ClassificationSuggestion < 100 ms; sync never blocks UI. |
| DG-4 | Sync consistency | Eventual consistency across devices; no silent data loss (LWW logged in sync status, MissionStatement versions preserved, Appointment conflicts resolved by user). |
| DG-5 | Portability | One Flutter codebase; all OS-specific code isolated in `PlatformServices`. |
| DG-6 | Modifiability | New calendar adapter or Covey strategy added as a new class without modifying other subsystems. |
| DG-7 | Usability & accessibility | Mission Statement persistently visible (Dashboard, task form, task list); single-field Inbox capture; voice input & screen reader (`Semantics`) support. |
| DG-8 | Low operating cost | Single stateless app server + single PostgreSQL database; zero appointment storage on server. |

---

## 2. Closed Three-Layer Client Architecture

**Strict layering rule (NO exceptions):**
1. **Presentation (`UserInterface`)** may call **ONLY** Application-layer **facades**. Zero business logic, zero direct repository/SQL/HTTP access.
2. **Application (8 subsystems)** may call **ONLY** allowed sibling Application facades (acyclic DAG below) and Infrastructure interfaces (`Repository<T>`, `PlatformServices`, and — for `AccountManagement` only — `CloudSync`). Application code **never writes SQL**.
3. **Infrastructure (`LocalStorage`, `CloudSync`, `PlatformServices`)** never calls Application or Presentation layers.

---

## 3. Subsystem Decomposition & Allowed Dependency Graph

### Client Subsystems (`SPTM App`)

| Subsystem | Layer | Facade / Entry | Realizes | Allowed Dependencies |
|---|---|---|---|---|
| `UserInterface` | Presentation | 10 Views | All UCs | All 8 Application facades |
| `MissionManagement` | Application | `MissionManager` | FR-1, UC-1 | `LocalStorage` |
| `TaskManagement` | Application | `TaskManager` | FR-2, FR-6, FR-7, FR-10, UC-2 | `MissionManagement`, `LocalStorage`, `PlatformServices` (`NotificationScheduler`) |
| `Prioritization` | Application | `PrioritizationService` | FR-3, UC-3 | `TaskManagement`, `LocalStorage` |
| `GTDWorkflow` | Application | `GTDService` | FR-4, UC-4 | `TaskManagement`, `LocalStorage`, `PlatformServices` (`VoiceInputService`) |
| `CalendarIntegration` | Application | `CalendarSyncService` | FR-5, UC-5 | `TaskManagement` (+ subscribes to `TaskChangedListener`), `LocalStorage`, `PlatformServices` (`CalendarAdapter`) |
| `ProgressTracking` | Application | `ProgressService` | FR-6, FR-7, UC-6 | `TaskManagement` (+ subscribes to `TaskChangedListener`), `LocalStorage` |
| `WeeklyReview` | Application | `WeeklyReviewService` | FR-8, UC-7 | `GTDWorkflow`, `TaskManagement`, `ProgressTracking`, `MissionManagement`, `AccountManagement`, `LocalStorage`, `PlatformServices` (`NotificationScheduler`) |
| `AccountManagement` | Application | `AuthService` | DG-2, FR-9 | `LocalStorage`, `CloudSync`, `PlatformServices` (`SecureKeyStore`) |
| `LocalStorage` | Infrastructure | `Repository<T>`, `LocalDatabase`, `ChangeLog` | DG-1, DG-2 | `PlatformServices` (`SecureKeyStore`) |
| `CloudSync` | Infrastructure | `SyncEngine`, `ApiClient` | DG-1, DG-4 | `LocalStorage`, `PlatformServices` (`SecureKeyStore`), `ServerAPI` (HTTPS) |
| `PlatformServices` | Infrastructure | `NotificationScheduler`, `SecureKeyStore`, `VoiceInputService`, `CalendarAdapter` | DG-5, FR-4, FR-5, FR-8, FR-10 | OS / Flutter plugins only |

**Critical acyclic rules:**
- `TaskManagement` **must NOT** import or depend on `CalendarIntegration`, `ProgressTracking`, `Prioritization`, `GTDWorkflow`, or `WeeklyReview`. It notifies downstream listeners solely via the `TaskChangedListener` observer interface.
- **Only `AccountManagement`** invokes `CloudSync` directly (login requests, user-triggered sync, sync status). Other Application subsystems rely transparently on `LocalStorage`'s `ChangeLog` outbox.

### Server Subsystems (`SPTM Sync Server`)

| Subsystem | Main Classes | Allowed Dependencies |
|---|---|---|
| `ServerAPI` | `AuthController`, `SyncController` | `IdentityService`, `SyncService` |
| `IdentityService` | `AccountService`, `TokenService`, `GoogleIdentityVerifier` | `ServerPersistence` |
| `SyncService` | `ChangeSetProcessor` | `ServerPersistence` |
| `ServerPersistence` | `PostgresRecordStore` | PostgreSQL 16 (JDBC over TLS), Encryption/KMS provider |

---

## 4. Required Design Patterns (SDD Section 3.2.2)

1. **Facade**: Every Application subsystem exposes a single facade (`MissionManager`, `TaskManager`, `PrioritizationService`, `GTDService`, `CalendarSyncService`, `ProgressService`, `WeeklyReviewService`, `AuthService`).
2. **Repository**: `Repository<T>` abstracts SQLite access; every write appends to `ChangeLog` inside the **same database transaction**.
3. **Observer**: `TaskManager.subscribe(TaskChangedListener)` emits `onTaskChanged(task)` so `CalendarIntegration` updates `DeadlineRepresentation` and `ProgressTracking` recalculates aggregates without reverse dependencies.
4. **Adapter**: `CalendarAdapter` interface (`readEvents`, `writeEvent`, `deleteEvent`) hides platform differences (`AndroidCalendarProviderAdapter`, `EventKitAdapter`, `WindowsAppointmentsAdapter`, plus an in-memory/mock adapter for testing and Linux fallback).
5. **Strategy**: `CoveyClassifier` (`isUrgent`, `isImportant`, `classify`) is injected into `PrioritizationService` so classification heuristics (e.g., adding estimated effort later) can be swapped cleanly.

---

## 5. Control Flow & Client Lifecycle State Machine

### Threading / Control Flow
- Flutter UI isolate runs an event loop; all facade methods touching DB or network return `Future` (async).
- Long-running work (cloud sync, calendar sync, report generation) runs off the UI thread (background isolate / async worker) so UI never stalls.
- Sync triggers: app start, return to foreground, connectivity restored (`ConnectivityMonitor`), 15-minute foreground timer while online, or explicit User request. `SyncEngine` uses a lock so only one sync runs at a time; concurrent triggers coalesce into one follow-up run.
- `Appointment` sync is **user-initiated only** (RAD UC-5). `DeadlineRepresentation` writes happen immediately on `TaskChanged` (even offline) to the OS calendar store.

### Client Lifecycle States (`states.dot`)
```text
[*] -> Starting
Starting -> FirstRun      [no local database] -> SignedOut (/ create & encrypt DB)
Starting -> Unlocking     [local database exists]
Unlocking -> SignedOut    [no valid session]
Unlocking -> Online       [session valid & server reachable]
Unlocking -> Offline      [session valid & server unreachable]
Unlocking -> Recovering   [database cannot be opened]
SignedOut -> Online       [logIn() / initial pull]
SignedIn (Online <-> Offline on connectivity lost/restored -> syncNow())
SignedIn -> SignedOut     [logOut() or refresh token rejected]
SignedIn -> Recovering    [database corrupted]
Recovering -> Online      [session valid / rebuild from server copy]
Recovering -> SignedOut   [no valid session]
SignedIn | SignedOut -> ShuttingDown [app closed / commit open tx, keep outbox] -> [*]
```
Note for local offline development/demo: keep a clean local-first onboarding mode or local dev sync server so the app is testable end-to-end without cloud KMS or Google OIDC credentials.
