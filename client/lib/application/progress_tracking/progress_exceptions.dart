/// A request that `ProgressService` rejected without changing anything.
sealed class ProgressException implements Exception {
  const ProgressException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class ProgressValidationException extends ProgressException {
  const ProgressValidationException(super.message);
}

class TimeSpentEntryNotFoundException extends ProgressException {
  const TimeSpentEntryNotFoundException(this.entryId)
    : super('This time entry does not exist.');

  final String entryId;
}
