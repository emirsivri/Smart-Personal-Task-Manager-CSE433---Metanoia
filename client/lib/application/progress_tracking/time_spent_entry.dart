/// Time that the user spent on a Task on one day.
class TimeSpentEntry {
  const TimeSpentEntry({
    required this.id,
    required this.taskId,
    required this.date,
    required this.duration,
  });

  final String id;
  final String taskId;

  /// A calendar day, represented by its midnight in UTC. It must not be
  /// converted to another time zone.
  final DateTime date;

  /// At least one minute, in whole minutes.
  final Duration duration;
}
