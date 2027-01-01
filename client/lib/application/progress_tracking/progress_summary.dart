/// The progress of a Focus Area or of the whole mission until now.
class ProgressSummary {
  const ProgressSummary({
    required this.totalTasks,
    required this.completedTasks,
    required this.archivedTasks,
    required this.completionRate,
    required this.totalTimeSpent,
  });

  /// Includes the archived tasks.
  final int totalTasks;

  /// Includes the archived tasks, all of which are completed.
  final int completedTasks;
  final int archivedTasks;

  /// From 0 to 1, and 0 if there are no tasks.
  final double completionRate;
  final Duration totalTimeSpent;
}
