/// The day on which a user reviews their week, in the order of
/// [DateTime.weekday].
enum DayOfWeek {
  monday('Monday'),
  tuesday('Tuesday'),
  wednesday('Wednesday'),
  thursday('Thursday'),
  friday('Friday'),
  saturday('Saturday'),
  sunday('Sunday');

  const DayOfWeek(this.sqlName);

  factory DayOfWeek.fromSqlName(String sqlName) =>
      values.firstWhere((day) => day.sqlName == sqlName);

  /// The name under which the day is stored.
  final String sqlName;

  /// The value of [DateTime.weekday] on this day.
  int get weekday => index + 1;
}
