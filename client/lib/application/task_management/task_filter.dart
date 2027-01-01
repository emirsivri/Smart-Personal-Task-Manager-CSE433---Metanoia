import 'package:sptm_client/application/task_management/task_status.dart';

/// Restricts a task query. Criteria that are null do not restrict it.
class TaskFilter {
  const TaskFilter({
    this.focusAreaId,
    this.contextId,
    this.dueBefore,
    this.status,
    this.includeArchived = false,
  });

  final String? focusAreaId;
  final String? contextId;
  final DateTime? dueBefore;
  final TaskStatus? status;
  final bool includeArchived;
}
