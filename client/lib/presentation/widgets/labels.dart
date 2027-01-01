import 'package:intl/intl.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';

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

extension ReportPeriodLabel on ReportPeriod {
  String get label => switch (this) {
    ReportPeriod.day => 'Day',
    ReportPeriod.week => 'Week',
    ReportPeriod.month => 'Month',
  };
}

extension DayOfWeekLabel on DayOfWeek {
  String get label => sqlName;
}

extension ReviewStepLabel on ReviewStep {
  String get label => switch (this) {
    ReviewStep.emptyInbox => 'Empty Inbox',
    ReviewStep.reviewOverdueAndDeferred => 'Overdue & Deferred Tasks',
    ReviewStep.reviewWeeklyReport => 'Weekly Progress Report',
    ReviewStep.reviewMissionStatement => 'Mission Statement',
  };
}

/// Such as `07:05`.
String formatTime(int hour, int minute) =>
    DateFormat('HH:mm').format(DateTime(2000, 1, 1, hour, minute));

/// Formats an instant as the day on which it falls for the user.
String formatDate(DateTime date) =>
    DateFormat('d MMM y').format(date.toLocal());

String formatDateTime(DateTime date) =>
    DateFormat('d MMM y, HH:mm').format(date.toLocal());

/// Formats a calendar day, which does not depend on a time zone.
String formatDay(DateTime day) => DateFormat('d MMM y').format(day);

/// Such as `2 h 15 min`, `2 h` or `0 min`.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  return [
    if (hours > 0) '$hours h',
    if (minutes > 0 || hours == 0) '$minutes min',
  ].join(' ');
}

/// Formats a share from 0 to 1.
String formatPercentage(double share) => '${(share * 100).round()}%';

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
