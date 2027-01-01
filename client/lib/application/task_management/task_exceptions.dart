/// A request that `TaskManager` rejected without changing anything.
sealed class TaskException implements Exception {
  const TaskException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Required input is missing or invalid (UC-2 5a).
class TaskValidationException extends TaskException {
  TaskValidationException(this.missingOrInvalidFields)
    : super('Missing or invalid: ${missingOrInvalidFields.join(', ')}.');

  /// Names of the properties to highlight, as in `TaskData`, `Subtask` and
  /// `ChecklistItem`.
  final Set<String> missingOrInvalidFields;
}

class TaskNotFoundException extends TaskException {
  const TaskNotFoundException(this.taskId) : super('This task does not exist.');

  final String taskId;
}

class SubtaskNotFoundException extends TaskException {
  const SubtaskNotFoundException(this.subtaskId)
    : super('This subtask does not exist.');

  final String subtaskId;
}

class ChecklistItemNotFoundException extends TaskException {
  const ChecklistItemNotFoundException(this.checklistItemId)
    : super('This checklist item does not exist.');

  final String checklistItemId;
}

/// The current state of the task does not allow the request.
class TaskStateException extends TaskException {
  const TaskStateException(super.message);
}
