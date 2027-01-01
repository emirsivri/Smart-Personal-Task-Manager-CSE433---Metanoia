/// There is no suggestion to accept, because none was made or because it was
/// already accepted or overridden.
class NoPendingSuggestionException implements Exception {
  const NoPendingSuggestionException(this.taskId);

  final String taskId;

  String get message => 'There is no suggestion to accept for this task.';

  @override
  String toString() => 'NoPendingSuggestionException: $message';
}
