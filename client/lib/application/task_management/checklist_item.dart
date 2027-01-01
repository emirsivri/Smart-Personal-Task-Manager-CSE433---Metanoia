class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.taskId,
    required this.text,
    required this.done,
    required this.position,
  });

  final String id;
  final String taskId;
  final String text;
  final bool done;

  /// Counts from 0.
  final int position;
}
