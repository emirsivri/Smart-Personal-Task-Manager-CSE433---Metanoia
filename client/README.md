# SPTM Client (Flutter App)

Offline-first cross-platform Flutter client (Android, iOS, Windows, macOS, Linux) implementing the closed three-layer architecture defined in `../docs/spec/architecture.md`.

## Planned `lib/` Package Structure

```text
lib/
├── main.dart
├── app/                         # DI wiring, router, theme, lifecycle state machine
├── presentation/                # UserInterface subsystem (10 views; calls facades ONLY)
│   ├── dashboard/
│   ├── mission/
│   ├── tasks/
│   ├── covey/
│   ├── inbox/
│   ├── calendar/
│   ├── reports/
│   ├── weekly_review/
│   ├── auth/
│   └── widgets/
├── application/                 # 8 subsystems, each exposing a single facade
│   ├── mission_management/      # MissionManager (facade), MissionStatement, MissionStatementVersion, FocusArea
│   ├── task_management/         # TaskManager (facade), Task, Subtask, ChecklistItem, TaskFilter, TaskChangedListener
│   ├── prioritization/          # PrioritizationService (facade), CoveyClassifier, ClassificationSuggestion
│   ├── gtd_workflow/            # GTDService (facade), InboxItem, Context
│   ├── calendar_integration/    # CalendarSyncService (facade), Appointment, DeadlineRepresentation, AppointmentConflict
│   ├── progress_tracking/       # ProgressService (facade), TimeSpentEntry, ProgressCalculator, ReportGenerator
│   ├── weekly_review/           # WeeklyReviewService (facade), WeeklyReviewSession, ReviewReminderScheduler
│   └── account_management/      # AuthService (facade), User, Session
└── infrastructure/              # 3 subsystems
    ├── local_storage/           # LocalDatabase (SQLite+SQLCipher), ChangeLog, Repository<T> impls
    ├── cloud_sync/              # SyncEngine, ApiClient, RecordConflictResolver, ConnectivityMonitor
    └── platform_services/       # CalendarAdapter (+ platform impls), NotificationScheduler, SecureKeyStore, VoiceInputService
```

## Phase 0 Bootstrap Command
Once Flutter SDK is installed, initialize inside `client/`:
```bash
flutter create --org com.metanoia --project-name sptm_client .
```
