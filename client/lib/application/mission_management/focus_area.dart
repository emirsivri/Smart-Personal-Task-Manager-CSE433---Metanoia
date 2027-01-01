/// An area of life or work that realizes the Mission Statement.
class FocusArea {
  const FocusArea({
    required this.id,
    required this.missionStatementId,
    required this.name,
    required this.description,
  });

  final String id;
  final String missionStatementId;
  final String name;
  final String description;
}
