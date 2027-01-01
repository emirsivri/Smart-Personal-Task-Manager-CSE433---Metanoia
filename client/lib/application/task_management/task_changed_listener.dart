import 'dart:async';

import 'package:sptm_client/application/task_management/task.dart';

/// Lets subsystems that depend on `TaskManagement` react to its changes.
abstract interface class TaskChangedListener {
  /// Called after [task] was created, changed or deleted.
  ///
  /// For a deleted task, [task] is its last state and
  /// `TaskManager.getTaskById` returns null.
  FutureOr<void> onTaskChanged(Task task);
}
