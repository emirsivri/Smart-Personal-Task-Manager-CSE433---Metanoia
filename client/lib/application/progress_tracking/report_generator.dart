import 'package:sptm_client/application/progress_tracking/progress_calculator.dart';
import 'package:sptm_client/application/progress_tracking/progress_report.dart';
import 'package:sptm_client/application/progress_tracking/report_period.dart';
import 'package:sptm_client/application/progress_tracking/time_spent_entry.dart';
import 'package:sptm_client/application/task_management/task_management.dart';

/// Builds ProgressReports.
class ReportGenerator {
  const ReportGenerator([this._calculator = const ProgressCalculator()]);

  final ProgressCalculator _calculator;

  /// The first and last day of [period] if it ends on [referenceDate].
  ({DateTime start, DateTime end}) windowOf(
    ReportPeriod period,
    DateTime referenceDate,
  ) {
    final end = ProgressCalculator.dayOf(referenceDate);
    return (start: end.subtract(Duration(days: period.days - 1)), end: end);
  }

  /// [tasks] must include the archived ones. Entries outside of the period and
  /// entries of other tasks are ignored.
  ProgressReport build(
    ReportPeriod period, {
    required DateTime referenceDate,
    required List<Task> tasks,
    required Iterable<TimeSpentEntry> entries,
    required Iterable<String> focusAreaIds,
  }) {
    final (:start, :end) = windowOf(period, referenceDate);
    final tasksById = {for (final task in tasks) task.id: task};
    final timePerDay = {
      for (var i = 0; i < period.days; i++)
        start.add(Duration(days: i)): Duration.zero,
    };
    final timePerFocusArea = {for (final id in focusAreaIds) id: Duration.zero};
    final included = <TimeSpentEntry>[];
    final completedTaskIds = <String>{};
    var directMissionTime = Duration.zero;
    for (final entry in entries) {
      final task = tasksById[entry.taskId];
      final timeOfDay = timePerDay[entry.date];
      if (task == null || timeOfDay == null) {
        continue;
      }
      included.add(entry);
      timePerDay[entry.date] = timeOfDay + entry.duration;
      if (task.focusAreaId case final focusAreaId?) {
        timePerFocusArea[focusAreaId] =
            (timePerFocusArea[focusAreaId] ?? Duration.zero) + entry.duration;
      } else {
        directMissionTime += entry.duration;
      }
      if (task.status == TaskStatus.completed) {
        completedTaskIds.add(task.id);
      }
    }
    return ProgressReport(
      period: period,
      periodStart: start,
      periodEnd: end,
      completedTasks: completedTaskIds.length,
      totalTimeSpent: _calculator.timeSpent(included),
      timePerFocusArea: timePerFocusArea,
      directMissionTime: directMissionTime,
      buckets: [
        for (final MapEntry(key: date, value: timeSpent) in timePerDay.entries)
          ProgressBucket(date: date, timeSpent: timeSpent),
      ],
    );
  }
}
