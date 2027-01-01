import 'package:sptm_client/application/task_management/priority.dart';

/// The properties of a Task that the user edits in the task form.
///
/// Updating a task replaces all of them, so omitted ones are cleared.
class TaskData {
  const TaskData({
    required this.title,
    this.description = '',
    this.dueDate,
    this.location,
    required this.priority,
    this.missionStatementId,
    this.focusAreaId,
    this.sourceAppointmentRef,
  });

  final String title;
  final String description;
  final DateTime? dueDate;
  final String? location;
  final Priority priority;

  /// Exactly one of this and [focusAreaId] must be set.
  final String? missionStatementId;
  final String? focusAreaId;
  final String? sourceAppointmentRef;
}
