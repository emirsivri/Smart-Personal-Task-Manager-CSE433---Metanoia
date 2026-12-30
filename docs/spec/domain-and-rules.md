# SPTM Domain Model, Facade Contracts & Business Rules

Derived from **RAD v1.1** (Sections 3.2, 3.4.2–3.4.4), **SDD v1.1** (Sections 3.2.1, 4, 6), **Problem Statement**, and `SDD_diagrams/SubsystemsA–D.dot`.

---

## 1. Enumerations

- **`TaskStatus`**: `NotStarted`, `InProgress`, `Completed`, `Deferred`
  *(Note: `Archived` is NOT a `TaskStatus` enum value — it is a separate boolean lifecycle flag `archived` on `Task`.)*
- **`Priority`**: `High`, `Medium`, `Low`
- **`CoveyQuadrant`**:
  - `Q1` — Urgent and Important
  - `Q2` — Not Urgent and Important
  - `Q3` — Urgent and Not Important
  - `Q4` — Not Urgent and Not Important
- **`DayOfWeek`**: `Monday`, `Tuesday`, `Wednesday`, `Thursday`, `Friday`, `Saturday`, `Sunday`
- **`ReportPeriod`**: `Day`, `Week`, `Month`
- **`ReviewStep`**: `EmptyInbox`, `ReviewOverdueAndDeferred`, `ReviewWeeklyReport`, `ReviewMissionStatement`

---

## 2. Persistent Domain Entities (Exact RAD/SDD Names)

Every synchronized entity carries sync metadata: `id` (UUID), `ownerId` (UUID), `updatedAt` (UTC `DateTime`), `version` (int, server-assigned), `deleted` (bool tombstone).

### `MissionManagement`
- **`MissionStatement`**: `id` (= `ownerId`, at most 1 per User), `currentVersion: int`, `lastUpdated: DateTime`
- **`MissionStatementVersion`**: `id`, `missionStatementId`, `versionNo: int`, `text: String`, `createdAt: DateTime` (1..* history of `MissionStatement`)
- **`FocusArea`**: `id`, `missionStatementId`, `name: String`, `description: String` (0..* children of `MissionStatement`)

### `TaskManagement`
- **`Task`**:
  - `id`, `title: String`, `description: String`
  - `dueDate: DateTime?`, `location: String?`
  - `priority: Priority`, `status: TaskStatus` (initial: `NotStarted`)
  - `quadrant: CoveyQuadrant?` (initial: `null` / unclassified)
  - `nextAction: bool` (default: `false`), `archived: bool` (default: `false`)
  - `missionStatementId: UUID?`, `focusAreaId: UUID?` (**XOR — exactly one MUST be non-null**)
  - `sourceAppointmentRef: String?` (optional link when created from an `Appointment`)
- **`Subtask`**: `id`, `taskId`, `title: String`, `status: TaskStatus`, `position: int`
- **`ChecklistItem`**: `id`, `taskId`, `text: String`, `done: bool`, `position: int`
- **`TaskFilter`** *(value object)*: `focusAreaId: UUID?`, `contextId: UUID?`, `dueBefore: DateTime?`, `status: TaskStatus?`, `includeArchived: bool`

### `Prioritization`
- **`ClassificationSuggestion`** *(transient)*: `quadrant: CoveyQuadrant`, `reason: String`

### `GTDWorkflow`
- **`InboxItem`**: `id`, `text: String`, `capturedOn: DateTime`, `processed: bool`
- **`Context`**: `id`, `name: String` (e.g. `@home`, `@work`, `@phone`, `@computer`; unique per user)
- Many-to-many association `Task <-> Context` (`task_context`)

### `CalendarIntegration`
- **`Appointment`** *(device-local ONLY, never pushed to Sync Server)*:
  - `id`, `externalId: String?`, `calendarId: String?`, `title: String`, `start: DateTime`, `end: DateTime`, `location: String?`, `notes: String?`, `pendingChange: bool`
- **`DeadlineRepresentation`**:
  - `id`, `taskId` (0..1 per Task), `dueDateTime: DateTime`, `lastSynchronized: DateTime`, `externalId: String`
- **`AppointmentConflict`** *(transient)*: `conflictId`, `localVersion: Appointment`, `externalVersion: Appointment`

### `ProgressTracking`
- **`TimeSpentEntry`**: `id`, `taskId`, `date: Date`, `durationMinutes: int` (must be `> 0`)
- **`ProgressReport`** *(transient)*: `period: ReportPeriod`, `completedTasks: int`, `timePerFocusArea: Map<UUID, Duration>`

### `WeeklyReview`
- **`WeeklyReviewSession`** *(transient)*: `startedAt: DateTime`, `currentStep: ReviewStep`, `completed: bool`

### `AccountManagement`
- **`User`**: `id`, `name: String`, `email: String`, `weeklyReviewDay: DayOfWeek`, `weeklyReviewTime: TimeOfDay`, `reviewReminderEnabled: bool`, `lastReviewAt: DateTime?`
- **`Session`** *(transient / backed by `SecureKeyStore`)*: `userId: UUID`, `expiresAt: DateTime`

---

## 3. Non-Negotiable Business Rules & Invariants

1. **Mission Statement Versioning (FR-1 / UC-1):**
   - A `User` owns at most one `MissionStatement`.
   - Empty `MissionStatement` text MUST be rejected with a warning; nothing saved (UC-1 3a).
   - Every saved edit increments `currentVersion` and creates a new immutable `MissionStatementVersion` with timestamp; previous versions remain viewable in read-only mode (UC-1 2a).
   - First-time users with no Mission Statement see a guided prompt reflecting on values, goals, and long-term aspirations.

2. **Focus Area Deletion Guard (UC-1 4a):**
   - `MissionManager.removeFocusArea(id)` MUST fail if any **active (non-completed / non-archived, non-deleted)** `Task` is linked to that `FocusArea`, instructing the user to reassign or complete linked tasks first.
   - If only Completed/Archived tasks reference it, soft-delete (tombstone) preserves report integrity (`ON DELETE RESTRICT` at physical purge).

3. **Task Creation Validation & XOR Constraint (FR-2 / UC-2):**
   - `title` must be non-empty.
   - **XOR rule:** Every `Task` MUST have **either** `missionStatementId != null && focusAreaId == null` **or** `missionStatementId == null && focusAreaId != null`. Never both null, never both set.
   - A new `Task` always starts with `status = NotStarted`, `archived = false`, `quadrant = null`.
   - Invalid input rejects save and highlights missing fields (UC-2 5a).

4. **Task Lifecycle State Machine (RAD Figure 3):**
   - Active states & allowed transitions:
     - `NotStarted` -> `InProgress` (`start`) | `Deferred` (`defer`)
     - `InProgress` -> `NotStarted` (`reset`) | `Completed` (`complete`) | `Deferred` (`defer`)
     - `Deferred` -> `InProgress` (`resume`)
     - `Completed` -> `InProgress` (`reopen`)
     - *(RAD also notes the user can change active status directly as needed, while respecting the Archive boundary below.)*
   - **Archive rule:** ONLY a task with `status == Completed` can be archived (`archiveTask(id)` sets `archived = true`).
   - **Irreversibility:** Once `archived == true`, the task CANNOT transition back to an active status. Archived tasks remain queryable for reports (FR-7).
   - **Deferred & Next Actions:** Setting a task to `Deferred` excludes it from Next Actions (UC-6 5a).

5. **Covey Matrix Classification Suggestion (FR-3 / UC-3):**
   - Default `CoveyClassifier` strategy:
     - `isUrgent(task)`: `true` iff `task.dueDate != null` and `dueDate` is **less than 3 days away** (`dueDate.difference(now) < Duration(days: 3)`). If `dueDate == null`, `isUrgent == false`.
     - `isImportant(task)`: `true` iff `task.priority == Priority.High || task.priority == Priority.Medium`; `false` if `Priority.Low`.
     - Quadrant mapping: `(Urgent, Important) -> Q1`, `(!Urgent, Important) -> Q2`, `(Urgent, !Important) -> Q3`, `(!Urgent, !Important) -> Q4`.
   - **Accept-before-apply rule:** Calling `suggestQuadrant(taskId)` NEVER mutates `task.quadrant`. A quadrant is stored only after `acceptSuggestion(taskId)` or manual `setQuadrant(taskId, quadrant)`.
   - Unclassified tasks (`quadrant == null`) appear in `TaskListView`, NEVER in `CoveyQuadrantView`.

6. **GTD Workflow (FR-4 / UC-4):**
   - Capturing an `InboxItem` requires only a single text field (or voice input) and works offline.
   - Processing an `InboxItem`: either convert to a `Task` via `convertToTask(itemId, data)` (marks `processed = true` and delegates creation to `TaskManager.createTask`) or delete if non-actionable (`deleteInboxItem`).
   - Users can create custom `Context`s (unique name per user, e.g., `@home`, `@work`, `@phone`) and assign multiple contexts to a `Task`.
   - `getNextActions(contextId)` returns non-archived, non-deferred, non-completed tasks marked `nextAction == true`, optionally filtered by `contextId`.

7. **Calendar Integration (FR-5 / UC-5):**
   - `Appointment` sync is **only** triggered when the user calls `CalendarSyncService.synchronize()`.
   - If the same `Appointment` was modified both locally (`pendingChange == true`) and externally, produce an `AppointmentConflict` and wait for `resolveConflict(conflictId, choice)`.
   - `createTaskFromAppointment(appointmentId)` pre-fills `sourceAppointmentRef` and `title` from the Appointment (user may edit before saving).
   - `DeadlineRepresentation` is separate from `Appointment`. When deadline sync is enabled for a `Task`, `CalendarIntegration` listens to `TaskChangedListener.onTaskChanged(task)` and automatically creates/updates/deletes the external deadline entry.

8. **Progress Tracking & Time Logging (FR-6, FR-7 / UC-6):**
   - `TimeSpentEntry.durationMinutes` MUST be `> 0`. Users can add, edit, or delete entries.
   - Checklist completion percentage = `doneItems / totalItems` (0% if empty).
   - `FocusArea` progress and `Mission` progress aggregate task completion counts/rates and total time spent (including archived completed tasks!).
   - `generateReport(period)` aggregates completed tasks and time spent per `FocusArea` for `Day`, `Week`, or `Month`.

9. **Guided Weekly Review & Reminders (FR-8, FR-10 / UC-7):**
   - 4 guided steps: (1) Empty Inbox -> (2) Review overdue & deferred tasks -> (3) Inspect weekly progress report -> (4) Review/edit Mission Statement.
   - `finishReview()` updates `User.lastReviewAt = now` and reschedules the next reminder.
   - `postponeReview()` keeps the Dashboard reminder visible until the review is finished.
   - `TaskManager` schedules/cancels local deadline reminders via `NotificationScheduler` when tasks with `dueDate` are created/updated/completed/deleted (FR-10).

---

## 4. Subsystem Facade Service Contracts (SDD Section 4)

- **`MissionManager`**: `saveMissionStatement(text)`, `getCurrentMissionStatement()`, `getVersionHistory()`, `getVersion(no)`, `addFocusArea(name, description)`, `renameFocusArea(id, name)`, `removeFocusArea(id)`
- **`TaskManager`**: `createTask(data)`, `updateTask(id, data)`, `deleteTask(id)`, `archiveTask(id)`, `changeStatus(id, status)`, `addSubtask(id, title)`, `addChecklistItem(id, text)`, `toggleChecklistItem(itemId)`, `findTasks(filter)`, `subscribe(TaskChangedListener)`
- **`PrioritizationService`**: `suggestQuadrant(taskId) -> ClassificationSuggestion`, `acceptSuggestion(taskId)`, `setQuadrant(taskId, quadrant)`, `getQuadrantView() -> Map<CoveyQuadrant, List<Task>>`
- **`GTDService`**: `captureInboxItem(text)`, `captureByVoice()`, `getUnprocessedItems()`, `convertToTask(itemId, data)`, `deleteInboxItem(itemId)`, `createContext(name)`, `assignContext(taskId, contextId)`, `markNextAction(taskId)`, `getNextActions(contextId)`
- **`CalendarSyncService`**: `connectCalendar(calendarId)`, `synchronize() -> SyncResult`, `getAppointments(range)`, `createAppointment(data)`, `updateAppointment(id, data)`, `deleteAppointment(id)`, `resolveConflict(conflictId, choice)`, `createTaskFromAppointment(appointmentId)`, `setDeadlineSync(taskId, enabled)`, `updateDeadlineRepresentation(taskId)`
- **`ProgressService`**: `addTimeSpentEntry(taskId, date, duration)`, `editTimeSpentEntry(id, duration)`, `deleteTimeSpentEntry(id)`, `getChecklistCompletion(taskId)`, `getFocusAreaProgress(id)`, `getMissionProgress()`, `generateReport(period) -> ProgressReport`
- **`WeeklyReviewService`**: `startReview() -> WeeklyReviewSession`, `completeStep(step)`, `postponeReview()`, `finishReview()`, `setReviewSchedule(day, time, enabled)`
- **`AuthService`**: `register(name, email, password)`, `logIn(email, password)`, `logInWithGoogle()`, `logOut()`, `getCurrentUser()`, `isAuthenticated()`, `requestSync()`, `getSyncStatus()`
