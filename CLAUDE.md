# CLAUDE.md — Smart Personal Task Manager (SPTM)

CSE443 Object-Oriented Analysis & Design term project (Group **Metanoia**).
SPTM is an **offline-first** personal productivity system combining Stephen Covey's Mission Statement & 4-Quadrant Matrix with David Allen's GTD workflow, progress analytics, and calendar integration.

---

## 1. Repository Layout

- `client/` — **Flutter (Dart)** cross-platform app (Windows, macOS, Linux, Android, iOS).
- `server/` — **Spring Boot (Java 21)** stateless REST Sync & Identity server + PostgreSQL 16.
- `docs/spec/` — **Authoritative implementation specs** (always read the relevant file before coding):
  - `docs/spec/architecture.md` — 16 subsystems, closed 3-layer rules, allowed dependency DAG, 5 patterns, client lifecycle.
  - `docs/spec/domain-and-rules.md` — Exact entity/enum/facade names, method signatures, and business invariants.
  - `docs/spec/database-schema.md` — Shared SQLite (SQLCipher) + PostgreSQL schema, constraints, outbox, encrypted columns.
  - `docs/spec/api-and-sync.md` — REST `/auth/*` & `/sync/*` endpoints, JWT/Argon2id/AES-256-GCM, push/pull & conflict rules.
  - `docs/spec/ui-screens.md` — 10 views, RAD wireframe layout, persistent Mission Statement & accessibility rules.
- `docs/roadmap.md` — Phased delivery plan with checkboxes and acceptance criteria.
- `docs/deliverables/` — Original RAD v1.1, SDD v1.1, Problem Statement, and `SDD_diagrams.zip` (reference archive; do not modify).

---

## 2. Non-Negotiable Architecture Rules

1. **Closed Three-Layer Client (`Presentation → Application → Infrastructure`)**:
   - `presentation/` (`UserInterface`) calls **ONLY** Application-layer facades. Zero business logic, zero SQL, zero HTTP in UI widgets.
   - `application/` (8 subsystems) communicates with sibling subsystems **ONLY** through facades along the acyclic DAG in `docs/spec/architecture.md`, and touches persistence **ONLY** through `Repository<T>` interfaces. Application code **never writes SQL**.
   - `TaskManagement` must **NEVER** depend on `Prioritization`, `GTDWorkflow`, `CalendarIntegration`, `ProgressTracking`, or `WeeklyReview`. Downstream updates use the `TaskChangedListener` **Observer**.
   - **Only `AccountManagement` (`AuthService`)** may call `CloudSync` (`SyncEngine` / `ApiClient`). Other Application subsystems rely transparently on `LocalStorage`'s `ChangeLog` outbox.
   - All OS/platform APIs (calendar, secure storage, notifications, voice) live exclusively inside `infrastructure/platform_services/`.
2. **Exact RAD/SDD Naming**: Keep the domain class, enum, and facade names from `docs/spec/domain-and-rules.md` (`MissionManager`, `TaskManager`, `PrioritizationService`, `CoveyClassifier`, `GTDService`, `CalendarSyncService`, `ProgressService`, `WeeklyReviewService`, `AuthService`, etc.) so code stays 100% traceable to the RAD/SDD for grading.
3. **Required Design Patterns**: Facade (8 Application subsystems), Repository (`LocalStorage`), Observer (`TaskChangedListener`), Adapter (`CalendarAdapter`), Strategy (`CoveyClassifier`).

---

## 3. Critical Domain Invariants (Must Enforce in Code & Tests)

- **Task–Mission XOR**: Every `Task` links to **either** `MissionStatement` **or** one `FocusArea` — never both, never neither.
- **FocusArea delete guard**: Reject removing a `FocusArea` while any active (non-completed, non-archived, non-deleted) `Task` references it.
- **Task lifecycle**: Starts `NotStarted`; only `Completed` tasks may be archived (`archived = true`); archived tasks **cannot** return to an active state; `Deferred` tasks are excluded from Next Actions.
- **Covey suggestion vs. assignment**: `suggestQuadrant()` computes `isUrgent` (`dueDate < 3 days`, false if null) and `isImportant` (`High`/`Medium`), returning a transient `ClassificationSuggestion` without mutating the task. Quadrant is stored only after explicit accept or manual selection. Unclassified tasks never appear in `CoveyQuadrantView`.
- **Calendar privacy & split**: `Appointment` is **device-local only** (never pushed to Sync Server); appointment sync is strictly user-initiated and conflicts prompt the user (`AppointmentConflict`). `DeadlineRepresentation` is separate and auto-updates via `TaskChangedListener`.
- **Atomic outbox & encryption**: Every local entity mutation writes its `change_log` entry in the same SQLite transaction. Server encrypts user text columns (AES-256-GCM per-user key) and always derives `owner_id` solely from the verified JWT `sub` claim.

---

## 4. Development & Verification Commands

- **Local PostgreSQL**: `docker compose up -d` (from repo root)
- **Flutter client (`client/`)**:
  - `flutter analyze`
  - `flutter test`
  - `flutter run -d windows` (or target device)
- **Spring Boot server (`server/`)**:
  - `mvn test`
  - `mvn spring-boot:run`

---

## 5. Working Agreements for Claude Code

- Work **one phase/task at a time** following `docs/roadmap.md`. Update checkboxes in `docs/roadmap.md` only after tests pass.
- For every subsystem or business invariant implemented, write **unit tests** covering both the happy path and RAD alternative/error flows (e.g., empty Mission Statement, XOR violation, FocusArea delete block, Archive irreversibility, Covey suggestion not auto-applied, sync conflict resolution).
- Never commit secrets (`.env`, keys, `google-services.json`, `.db` files).
- Keep commits small, focused, and scoped to a single task/subsystem.
