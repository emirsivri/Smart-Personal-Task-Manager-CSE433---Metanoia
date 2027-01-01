import 'package:sptm_client/application/weekly_review/review_step.dart';

/// The state of one Weekly Review at a point in time. Never stored.
class WeeklyReviewSession {
  const WeeklyReviewSession({
    required this.startedAt,
    this.currentStep = ReviewStep.emptyInbox,
    this.completedSteps = const {},
    this.completed = false,
  });

  /// In UTC.
  final DateTime startedAt;

  /// The first step that is not completed, or else the last step.
  final ReviewStep currentStep;
  final Set<ReviewStep> completedSteps;

  /// Whether the review was finished.
  final bool completed;
}
