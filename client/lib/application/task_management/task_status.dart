/// The status of a Task or Subtask. Being archived is a separate flag.
enum TaskStatus {
  notStarted('NotStarted'),
  inProgress('InProgress'),
  completed('Completed'),
  deferred('Deferred');

  const TaskStatus(this.sqlName);

  factory TaskStatus.fromSqlName(String sqlName) =>
      values.firstWhere((status) => status.sqlName == sqlName);

  /// The name under which the status is stored.
  final String sqlName;
}
