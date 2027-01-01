# SPTM Implementation Roadmap

Follow this phased plan in order. Each phase aligns with RAD v1.1 priorities (High → Medium → Low) and SDD v1.1 architecture. Complete unit/integration tests and verification commands before checking off a task.

---

## Phase 0 — Monorepo & Tooling Bootstrap
- [x] **0.1 Flutter client bootstrap (`client/`)**: Run `flutter create`, configure dependencies (`drift` / `sqflite_sqlcipher`, `flutter_secure_storage`, `uuid`, `intl`, `flutter_local_notifications`, `fl_chart`, `http`/`dio`), set up `lib/{app,presentation,application,infrastructure}/` folder structure.
- [x] **0.2 Spring Boot server bootstrap (`server/`)**: Initialize Maven Java 21 Spring Boot project (`web`, `security`, `jdbc`/`jpa`, `postgresql`, `flyway`, `validation`, `jwt`, `argon2`/BouncyCastle), add `application.yml` with `dev` profile, verify connection to `docker compose up -d` PostgreSQL 16.
- [x] **0.3 CI / local smoke checks**: Verify `flutter analyze`, `flutter test`, and `mvn test` all pass on empty skeletons.

**Acceptance:** Both `client/` and `server/` build and pass tests cleanly on a fresh checkout.

---

## Phase 1 — Core Offline-First MVP (RAD High Priority: FR-1, FR-2, FR-3)
*Goal: Fully working offline desktop/mobile app with encrypted local DB, Mission Statement, Tasks, and Covey Matrix.*

- [x] **1.1 `LocalStorage` & `PlatformServices` core**:
  - Implement `SecureKeyStore` (with in-memory fake for unit tests).
  - Implement `LocalDatabase` (SQLite + SQLCipher, WAL mode, versioned migration v1 matching `docs/spec/database-schema.md`).
  - Implement `ChangeLog` (atomic outbox recording inside DB transactions) and generic `Repository<T>` + concrete repositories for Mission, FocusArea, Task, Subtask, ChecklistItem.
- [x] **1.2 `MissionManagement` (FR-1 / UC-1)**:
  - `MissionManager` facade, `MissionStatement`, `MissionStatementVersion`, `FocusArea`.
  - Enforce: non-empty text, immutable version history, `FocusArea` delete guard when active tasks exist.
  - Unit tests for UC-1 happy path + alternative flows 2a, 3a, 4a.
- [x] **1.3 `TaskManagement` (FR-2 / UC-2)**:
  - `TaskManager` facade, `Task`, `Subtask`, `ChecklistItem`, `TaskFilter`, `TaskStatus`, `Priority`, `TaskChangedListener` observer.
  - Enforce: XOR linkage (Mission OR FocusArea), Task state machine, Completed-only irreversible Archive.
  - Unit tests for UC-2 happy path + alternative flows 1a, 1b, 1c, 5a + state machine transitions.
- [x] **1.4 `Prioritization` (FR-3 / UC-3)**:
  - `PrioritizationService` facade, `CoveyClassifier` (Strategy interface + default implementation), `ClassificationSuggestion`, `CoveyQuadrant`.
  - Enforce: `< 3 days` urgency rule, `High/Medium` importance rule, suggestion never mutates task until accepted/overridden, unclassified tasks excluded from `getQuadrantView()`.
  - Unit tests for all 4 quadrants, null dueDate, accept vs reject vs ignore.
- [x] **1.5 Core UI Screens (`UserInterface`)**:
  - Responsive navigation shell (`Dashboard`, `Task List`, `Covey View`, `Mission Statement`).
  - `MissionStatementView` (including guided first-time wizard & read-only version history).
  - `TaskListView` & `TaskFormView` (persistent Mission Statement reference, XOR selector, Subtasks, Checklist, inline validation, Covey suggestion prompt).
  - `CoveyQuadrantView` (2×2 grid matching RAD Figure 6 + Task Details side panel + drag/move quadrant + unclassified footer note).
  - Initial `DashboardView` (Mission banner, Focus Areas, Task Summary counters).

**Acceptance:** A user can onboard with a Mission Statement, create Focus Areas & Tasks offline, receive and accept/override Covey suggestions, manage Subtasks/Checklists, archive Completed tasks, and restart the app with all data persisted in encrypted SQLite.

---

## Phase 2 — GTD Workflow, Progress Tracking & Weekly Review (RAD Medium & Low Priority: FR-4, FR-6, FR-7, FR-8)
- [x] **2.1 `GTDWorkflow` (FR-4 / UC-4)**:
  - `GTDService` facade, `InboxItem`, `Context`, `InboxRepository`, `ContextRepository`.
  - Single-field quick capture, convert InboxItem to Task, delete non-actionable items, custom Context creation (unique per user), Next Actions filtering (excluding Deferred/Completed/Archived).
  - `InboxView` + global `+ Capture` action + Dashboard Next Actions card with Context filter.
- [x] **2.2 `ProgressTracking` (FR-6, FR-7 / UC-6)**:
  - `ProgressService` facade, `TimeSpentEntry`, `ProgressCalculator`, `ReportGenerator`, `ProgressReport`.
  - Subscribe to `TaskManager` via `TaskChangedListener` (Observer).
  - Enforce `durationMinutes > 0`, checklist completion %, Focus Area & Mission progress (including archived completed tasks), Day/Week/Month reports.
  - `ReportsView` (charts + period switcher) and Time Spent editor inside `TaskFormView`.
- [x] **2.3 `WeeklyReview` (FR-8 / UC-7)**:
  - `WeeklyReviewService` facade, `WeeklyReviewSession`, `ReviewReminderScheduler`.
  - Orchestrate `GTDService`, `TaskManager`, `ProgressService`, `MissionManager`, and user review schedule.
  - Enforce 4-step guided flow, postpone keeps reminder visible, finish records `lastReviewAt` and reschedules.
  - `WeeklyReviewView` + Dashboard Weekly Review reminder banner.

**Acceptance:** Full offline Covey + GTD + Progress + Weekly Review loop works end-to-end with unit & widget tests.

---

## Phase 3 — Sync Server, Auth & Multi-Device Sync (FR-9, DG-2, DG-4)
- [x] **3.1 Server Persistence & Flyway Migrations (`ServerPersistence`)**:
  - Flyway SQL schema matching `docs/spec/database-schema.md` (including CHECK constraints, `refresh_token`, `processed_change`).
  - `KeyProvider` interface (`DevLocalKeyProvider` + Cloud KMS stub) and AES-256-GCM column encryption service for all sensitive text fields.
  - `PostgresRecordStore` with strict `owner_id` scoping.
- [x] **3.2 Server Identity & Auth (`IdentityService`, `ServerAPI::AuthController`)**:
  - `/auth/register`, `/auth/login`, `/auth/google`, `/auth/refresh`, `/auth/logout`.
  - Argon2id password hashing, 5-attempt/15-min lockout, 15-min JWT + 30-day rotating hashed refresh token, `GoogleIdentityVerifier`.
  - Integration tests (Spring MockMvc / Testcontainers or local Postgres).
- [ ] **3.3 Server Sync (`SyncService`, `ServerAPI::SyncController`)**:
  - `POST /sync/push` (single transaction, `change_id` idempotency, row-level optimistic version check, `MissionStatementVersion` renumbering).
  - `GET /sync/pull?since={version}` (incremental delta + `fullResyncRequired` flag for >30 day offline devices).
  - Integration tests covering concurrent updates, idempotent retries, and cross-user isolation.
- [ ] **3.4 Client `AccountManagement` & `CloudSync`**:
  - `AuthService` facade, `User`, `Session`, `LoginView`, client lifecycle state machine (`Starting` → `FirstRun`/`Unlocking` → `SignedOut`/`SignedIn(Online|Offline)`/`Recovering`).
  - `SyncEngine`, `ApiClient` (with 401 silent refresh + 10 s timeout + exponential backoff), `RecordConflictResolver` (LWW + MissionVersion preservation + Context merge), `ConnectivityMonitor`.
  - Sync status indicator & manual sync trigger on Dashboard.

**Acceptance:** Two client instances logged into the same account stay consistent across offline edits, conflicts resolve per SDD Section 3.6.1 without silent data loss, and DB inspection shows encrypted text columns on the server.

---

## Phase 4 — Calendar Integration, Reminders & Accessibility (FR-5, FR-10, DG-5, DG-7)
- [ ] **4.1 `CalendarIntegration` & `CalendarAdapter` (FR-5 / UC-5)**:
  - `CalendarAdapter` interface + `MockCalendarAdapter` (for tests/Linux) + platform adapters (`AndroidCalendarProviderAdapter`, `EventKitAdapter`, `WindowsAppointmentsAdapter`).
  - `CalendarSyncService` facade: user-initiated Appointment sync, `AppointmentConflict` detection & user resolution, `createTaskFromAppointment`, Observer subscription on `TaskManager` for automatic `DeadlineRepresentation` sync.
  - `AppointmentView` (including conflict resolution dialog) + Dashboard Today's Appointments card.
- [ ] **4.2 Notifications & Reminders (FR-8, FR-10)**:
  - `NotificationScheduler` (`flutter_local_notifications`): schedule/cancel deadline reminders from `TaskManager` and weekly review reminders from `ReviewReminderScheduler`; reschedule in local timezone after every cloud sync.
- [ ] **4.3 Voice Input & Accessibility (DG-7)**:
  - `VoiceInputService` integration in `InboxView` and `TaskFormView`.
  - Audit Flutter `Semantics` labels, focus order, and contrast across all 10 views.

**Acceptance:** Calendar sync, conflict UI, task-from-appointment, deadline representations, local reminders, voice capture, and screen reader labels verified.

---

## Phase 5 — Verification, Performance & Demo Readiness
- [ ] **5.1 Performance check (DG-3)**: Seed 5,000 tasks in local SQLite and verify list/filter CRUD < 200 ms and `suggestQuadrant` < 100 ms.
- [ ] **5.2 Traceability & architecture audit**: Run `/arch-check` to verify zero closed-layer violations, zero cyclic dependencies, and full FR-1..FR-10 / UC-1..UC-7 coverage.
- [ ] **5.3 End-to-end demo script**: Prepare seed/demo walkthrough matching RAD scenarios (`missionDrivenTaskCapture`, `meetingToFollowUpTask`, `progressAndWeeklyReview`).
