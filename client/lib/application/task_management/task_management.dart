/// Application layer: `TaskManagement` subsystem, facade `TaskManager`.
///
/// Allowed dependencies: `MissionManagement`, `LocalStorage`,
/// `PlatformServices` (`NotificationScheduler`).
///
/// Never depends on any other Application subsystem; they subscribe through
/// `TaskChangedListener`.
library;

export 'checklist_item.dart';
export 'covey_quadrant.dart';
export 'priority.dart';
export 'subtask.dart';
export 'task.dart';
export 'task_changed_listener.dart';
export 'task_data.dart';
export 'task_exceptions.dart';
export 'task_filter.dart';
export 'task_manager.dart';
export 'task_status.dart';
