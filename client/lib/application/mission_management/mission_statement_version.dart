/// One immutable entry in the history of a Mission Statement.
class MissionStatementVersion {
  const MissionStatementVersion({
    required this.id,
    required this.missionStatementId,
    required this.versionNo,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String missionStatementId;

  /// Counts from 1.
  final int versionNo;
  final String text;
  final DateTime createdAt;
}
