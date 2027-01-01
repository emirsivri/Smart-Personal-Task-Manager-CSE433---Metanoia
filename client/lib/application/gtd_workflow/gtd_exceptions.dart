/// A request that `GTDService` rejected without changing anything.
sealed class GtdException implements Exception {
  const GtdException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A required text is empty, or the name of a Context is already in use.
class GtdValidationException extends GtdException {
  const GtdValidationException(super.message);
}

class InboxItemNotFoundException extends GtdException {
  const InboxItemNotFoundException(this.itemId)
    : super('This Inbox item does not exist.');

  final String itemId;
}

class InboxItemAlreadyProcessedException extends GtdException {
  const InboxItemAlreadyProcessedException(this.itemId)
    : super('This Inbox item has already been converted to a task.');

  final String itemId;
}

class ContextNotFoundException extends GtdException {
  const ContextNotFoundException(this.contextId)
    : super('This Context does not exist.');

  final String contextId;
}
