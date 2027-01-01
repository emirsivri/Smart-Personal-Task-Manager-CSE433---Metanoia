enum Priority {
  high('High'),
  medium('Medium'),
  low('Low');

  const Priority(this.sqlName);

  factory Priority.fromSqlName(String sqlName) =>
      values.firstWhere((priority) => priority.sqlName == sqlName);

  /// The name under which the priority is stored.
  final String sqlName;
}
