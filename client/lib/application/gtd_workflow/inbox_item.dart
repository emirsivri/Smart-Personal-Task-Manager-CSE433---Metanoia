/// A captured thought that the user has yet to think through.
class InboxItem {
  const InboxItem({
    required this.id,
    required this.text,
    required this.capturedOn,
    required this.processed,
  });

  final String id;
  final String text;

  /// In UTC.
  final DateTime capturedOn;

  /// Whether the item has been converted to a Task.
  final bool processed;
}
