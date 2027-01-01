/// A quadrant of the Covey matrix.
///
/// Belongs to `Prioritization`, but is defined here because Tasks store it and
/// `Prioritization` depends on this subsystem.
enum CoveyQuadrant {
  /// Urgent and important.
  q1('Q1'),

  /// Not urgent, but important.
  q2('Q2'),

  /// Urgent, but not important.
  q3('Q3'),

  /// Neither urgent nor important.
  q4('Q4');

  const CoveyQuadrant(this.sqlName);

  factory CoveyQuadrant.fromSqlName(String sqlName) =>
      values.firstWhere((quadrant) => quadrant.sqlName == sqlName);

  /// The name under which the quadrant is stored.
  final String sqlName;
}
