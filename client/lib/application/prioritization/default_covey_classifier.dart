import 'package:sptm_client/application/prioritization/classification_suggestion.dart';
import 'package:sptm_client/application/prioritization/covey_classifier.dart';
import 'package:sptm_client/application/task_management/task_management.dart';

/// Derives urgency from the due date and importance from the priority.
class DefaultCoveyClassifier implements CoveyClassifier {
  const DefaultCoveyClassifier({this._clock = _utcNow});

  static const _urgentWithin = Duration(days: 3);

  final DateTime Function() _clock;

  static DateTime _utcNow() => DateTime.now().toUtc();

  /// Whether the task is overdue or due in less than three days.
  @override
  bool isUrgent(Task task) => _isUrgentAt(_clock(), task);

  @override
  bool isImportant(Task task) => switch (task.priority) {
    Priority.high || Priority.medium => true,
    Priority.low => false,
  };

  @override
  CoveyQuadrant classify(Task task) => _classifyAt(_clock(), task);

  @override
  ClassificationSuggestion suggest(Task task) {
    // Read once, so that the quadrant and the reason always agree.
    final now = _clock();
    final urgency = _isUrgentAt(now, task) ? 'Urgent' : 'Not urgent';
    final importance = isImportant(task) ? 'Important' : 'Not important';
    return ClassificationSuggestion(
      quadrant: _classifyAt(now, task),
      reason:
          '$urgency: ${_describeDueDate(now, task)}. '
          '$importance: ${task.priority.name} priority.',
    );
  }

  static bool _isUrgentAt(DateTime now, Task task) {
    final dueDate = task.dueDate;
    return dueDate != null && dueDate.difference(now) < _urgentWithin;
  }

  CoveyQuadrant _classifyAt(DateTime now, Task task) =>
      switch ((_isUrgentAt(now, task), isImportant(task))) {
        (true, true) => CoveyQuadrant.q1,
        (false, true) => CoveyQuadrant.q2,
        (true, false) => CoveyQuadrant.q3,
        (false, false) => CoveyQuadrant.q4,
      };

  static String _describeDueDate(DateTime now, Task task) {
    final dueDate = task.dueDate;
    if (dueDate == null) {
      return 'no due date';
    }
    if (dueDate.isBefore(now)) {
      return 'overdue';
    }
    return _isUrgentAt(now, task)
        ? 'due in less than ${_urgentWithin.inDays} days'
        : 'due in ${_urgentWithin.inDays} days or more';
  }
}
