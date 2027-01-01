/// The time span of a ProgressReport, which ends on its reference day.
enum ReportPeriod {
  /// The reference day.
  day(1),

  /// The 7 days ending on the reference day.
  week(7),

  /// The 30 days ending on the reference day.
  month(30);

  const ReportPeriod(this.days);

  /// The number of calendar days, including the first and the last.
  final int days;
}
