# SPTM User Interface & Screen Specification

Derived from **RAD v1.1 Section 3.4.5** (Wireframes Figures 5–6), **Problem Statement Sections 3.1 & 4.2**, and **SDD v1.1 (`UserInterface.dot`)**.

---

## 1. Global UI, Navigation & Accessibility Rules

- **Strict Presentation Boundary**: Views call ONLY Application facades (`MissionManager`, `TaskManager`, `PrioritizationService`, `GTDService`, `CalendarSyncService`, `ProgressService`, `WeeklyReviewService`, `AuthService`). No business rules or DB queries in widgets.
- **Persistent Navigation Shell**:
  - Desktop/tablet: left sidebar (`Dashboard`, `Inbox (count)`, `Task List`, `Covey View`, `Calendar`, `Reports`, `Weekly Review`, `Mission Statement`) + top bar (`Search tasks...`, `+ Capture` quick-inbox button, sync status indicator).
  - Mobile: responsive adaptive layout (bottom navigation bar / drawer + persistent `+ Capture` action).
- **Mission Statement Visibility (Problem Statement 3.1 & DG-7)**:
  - Prominently displayed at the top of the **Dashboard**.
  - Visible/retrievable in `TaskFormView` (when creating/editing a task) and `TaskListView` to reinforce mission-driven decisions.
- **Accessibility (Problem Statement 4.2 & DG-7)**:
  - All interactive controls, quadrant cards, status chips, and charts include proper Flutter `Semantics` labels for screen readers.
  - Voice input trigger available on Inbox capture and Task creation (`VoiceInputService`).
  - Full keyboard navigation on desktop.

---

## 2. The 10 Views (`UserInterface` Subsystem)

| View | Facades Used | Core Capabilities & Flows |
|---|---|---|
| `DashboardView` | `MissionManager`, `GTDService`, `TaskManager`, `CalendarSyncService`, `WeeklyReviewService`, `AuthService` | Top banner with current Mission Statement (version + date + `Edit`), Focus Areas row (each with task count), Next Actions card with Context filter dropdown, Task Summary counters (`Not Started`, `In Progress`, `Completed`, `Deferred`), Today's Appointments card (`Open Calendar ->`), Weekly Review reminder banner (`Start review ->`), sync status badge + manual sync trigger. |
| `MissionStatementView` | `MissionManager` | Guided first-time reflection wizard if no statement exists; edit statement text (rejects empty); add/rename/remove Focus Areas (blocks removal with warning if active tasks exist); read-only version history list. |
| `TaskListView` | `TaskManager`, `MissionManager` | Filter bar (Focus Area, Context, due date, status, show archived toggle); mission context banner; task rows showing status, priority, quadrant badge (or `Unclassified`), due date; actions: edit, change status, archive (Completed only), delete (with confirmation). |
| `TaskFormView` | `MissionManager`, `TaskManager`, `PrioritizationService` | Mission Statement reference header; fields: title (required), description, due date/time, location, priority, XOR selector (Mission Statement OR one Focus Area), deadline sync toggle; inline Subtasks editor; inline Checklist items editor (with completion %); inline Time Spent entries editor (add/edit/delete); inline missing-field highlights; trigger Classification Suggestion after save/on request. |
| `CoveyQuadrantView` | `PrioritizationService` | Top bar toggle (`Task List` / `Covey View`) + `Focus Area` & `Context` filters; 2×2 grid (`Q1 Urgent & Important`, `Q2 Not Urgent & Important`, `Q3 Urgent & Not Important`, `Q4 Not Urgent & Not Important`); right-side (or sheet on mobile) Task Details panel with checklist toggles and `Move to quadrant` / drag-and-drop reclassification; Suggestion banner/dialog allowing Accept or Manual Override. **Explicitly excludes unclassified tasks** (with footer note pointing to Task List). |
| `InboxView` | `GTDService` | Single-field quick capture input + voice capture button (works offline); one-by-one processing workflow for unprocessed items: `Convert to Task` (assigns Contexts + Next Action flag) or `Delete` (non-actionable); Context manager (`@home`, `@work`, `@phone`, custom). |
| `AppointmentView` | `CalendarSyncService` | Calendar list/agenda view of Appointments; manual `Synchronize Calendar` button; create/edit/delete Appointment; `Create Task from Appointment` action (opens `TaskFormView` prefilled); side-by-side `AppointmentConflict` chooser modal when local & external versions collide. |
| `ReportsView` | `ProgressService` | Period selector (`Day`, `Week`, `Month`); completed tasks trend chart; time spent per Focus Area chart; Focus Area Progress and overall Mission Progress metrics (includes archived completed tasks). |
| `WeeklyReviewView` | `WeeklyReviewService` | Guided 4-step stepper: (1) Empty Inbox -> (2) Review overdue & deferred tasks -> (3) Inspect weekly Focus Area chart -> (4) Review/edit Mission Statement; `Postpone` (keeps Dashboard reminder) and `Finish Review` buttons; review schedule editor (day of week, time, enable/disable reminder). |
| `LoginView` | `AuthService` | E-mail + password login & registration forms; `Sign in with Google` button; clear lockout/error feedback; optional local biometric/PIN unlock gate on returning sessions. |
