import 'package:sptm_client/application/progress_tracking/report_period.dart';

/// What the user did in one period. Computed on request and never stored.
///
/// All days are represented by their midnight in UTC.
class ProgressReport {
  const ProgressReport({
    required this.period,
    required this.periodStart,
    required this.periodEnd,
    required this.completedTasks,
    required this.totalTimeSpent,
    required this.timePerFocusArea,
    required this.directMissionTime,
    required this.buckets,
  });

  final ReportPeriod period;

  /// The first day of the period.
  final DateTime periodStart;

  /// The last day of the period, which still belongs to it.
  final DateTime periodEnd;

  /// The number of tasks that were worked on in the period, according to their
  /// TimeSpentEntries, and that are completed by now. Archived ones count.
  ///
  /// When a task was completed is not stored, so completed tasks without
  /// logged time cannot be attributed to a period.
  final int completedTasks;

  /// The sum of [timePerFocusArea] and [directMissionTime].
  final Duration totalTimeSpent;

  /// By Focus Area id. Contains every current Focus Area, even without time,
  /// and removed ones that time was spent on.
  final Map<String, Duration> timePerFocusArea;

  /// The time spent on tasks that are linked to the Mission Statement itself.
  final Duration directMissionTime;

  /// The days of the period in order, including those without time.
  final List<ProgressBucket> buckets;
}

/// The share of one day in a ProgressReport.
class ProgressBucket {
  const ProgressBucket({required this.date, required this.timeSpent});

  final DateTime date;
  final Duration timeSpent;
}
