/// The personal Mission Statement of a user, as of its current version.
class MissionStatement {
  const MissionStatement({
    required this.id,
    required this.currentVersion,
    required this.lastUpdated,
    required this.currentText,
  });

  /// Equal to the id of the owner, who has at most one Mission Statement.
  final String id;
  final int currentVersion;
  final DateTime lastUpdated;
  final String currentText;
}
