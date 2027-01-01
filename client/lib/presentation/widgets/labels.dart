import 'package:intl/intl.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';

/// Opens the form for the given task, or for a new one. Completes when the form
/// is closed.
typedef OpenTask = Future<void> Function([String? taskId]);

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
    TaskStatus.notStarted => 'Not Started',
    TaskStatus.inProgress => 'In Progress',
    TaskStatus.completed => 'Completed',
    TaskStatus.deferred => 'Deferred',
  };
}

extension PriorityLabel on Priority {
  String get label => switch (this) {
    Priority.high => 'High',
    Priority.medium => 'Medium',
    Priority.low => 'Low',
  };
}

extension CoveyQuadrantLabel on CoveyQuadrant {
  String get label => switch (this) {
    CoveyQuadrant.q1 => 'Q1: Urgent and Important',
    CoveyQuadrant.q2 => 'Q2: Not Urgent and Important',
    CoveyQuadrant.q3 => 'Q3: Urgent and Not Important',
    CoveyQuadrant.q4 => 'Q4: Not Urgent and Not Important',
  };

  String get shortLabel => sqlName;
}

String formatDate(DateTime date) =>
    DateFormat('d MMM y').format(date.toLocal());

String formatDateTime(DateTime date) =>
    DateFormat('d MMM y, HH:mm').format(date.toLocal());

/// Names what [task] is linked to.
String linkLabel(Task task, List<FocusArea> focusAreas) {
  if (task.focusAreaId == null) {
    return 'Mission Statement';
  }
  for (final area in focusAreas) {
    if (area.id == task.focusAreaId) {
      return area.name;
    }
  }
  return 'Removed Focus Area';
}

/// Orders by due date, with undated tasks last, and then by title.
List<Task> sortTasks(Iterable<Task> tasks) => tasks.toList()
  ..sort((a, b) {
    final byDate = switch ((a.dueDate, b.dueDate)) {
      (final first?, final second?) => first.compareTo(second),
      (null, null) => 0,
      (null, _) => 1,
      (_, null) => -1,
    };
    return byDate != 0
        ? byDate
        : a.title.toLowerCase().compareTo(b.title.toLowerCase());
  });

List<FocusArea> sortFocusAreas(Iterable<FocusArea> areas) =>
    areas.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
