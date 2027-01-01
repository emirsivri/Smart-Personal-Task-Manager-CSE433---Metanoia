/// Infrastructure layer: `LocalStorage` subsystem: encrypted database, outbox and
/// repositories (`LocalDatabase`, `ChangeLog`, `Repository<T, F>`).
///
/// Allowed dependencies: `PlatformServices` (`SecureKeyStore`).
/// Never calls the Application or Presentation layers.
library;

export 'change_log.dart';
export 'checklist_item_repository.dart';
export 'context_repository.dart';
export 'focus_area_repository.dart';
export 'inbox_item_repository.dart';
export 'local_database.dart';
export 'local_user.dart';
export 'mission_repository.dart';
export 'repository.dart';
export 'subtask_repository.dart';
export 'task_context_repository.dart';
export 'task_repository.dart';
export 'time_spent_entry_repository.dart';
export 'user_account_repository.dart';
export 'user_data.dart';
