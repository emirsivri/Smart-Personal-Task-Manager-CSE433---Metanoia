import 'package:sptm_client/application/progress_tracking/time_spent_entry.dart';
import 'package:sptm_client/application/task_management/task_management.dart';

/// The formulas behind all progress figures.
class ProgressCalculator {
  const ProgressCalculator();

  /// The share of completed tasks, from 0 to 1, and 0 if there are none.
  double completionRate(List<Task> tasks) => tasks.isEmpty
      ? 0
      : tasks.where((task) => task.status == TaskStatus.completed).length /
            tasks.length;

  /// The time spent from day [from] to day [to], both inclusive. Bounds that
  /// are null do not restrict it, and their time of day is ignored.
  Duration timeSpent(
    Iterable<TimeSpentEntry> entries, {
    DateTime? from,
    DateTime? to,
  }) {
    final first = from == null ? null : dayOf(from);
    final last = to == null ? null : dayOf(to);
    var total = Duration.zero;
    for (final entry in entries) {
      if ((first == null || !entry.date.isBefore(first)) &&
          (last == null || !entry.date.isAfter(last))) {
        total += entry.duration;
      }
    }
    return total;
  }

  /// The calendar day of [moment] in its own time zone, as midnight in UTC.
  static DateTime dayOf(DateTime moment) =>
      DateTime.utc(moment.year, moment.month, moment.day);
}
