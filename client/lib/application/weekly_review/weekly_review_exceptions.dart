/// A request that `WeeklyReviewService` rejected without changing anything.
sealed class WeeklyReviewException implements Exception {
  const WeeklyReviewException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The time of a schedule is invalid, or a step would be skipped.
class WeeklyReviewValidationException extends WeeklyReviewException {
  const WeeklyReviewValidationException(super.message);
}

class NoActiveReviewSessionException extends WeeklyReviewException {
  const NoActiveReviewSessionException()
    : super('There is no Weekly Review in progress.');
}
