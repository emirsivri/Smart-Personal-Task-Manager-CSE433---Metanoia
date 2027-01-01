import 'package:sptm_client/application/task_management/task_management.dart';

/// A proposed quadrant, which the user may accept, override or ignore.
class ClassificationSuggestion {
  const ClassificationSuggestion({
    required this.quadrant,
    required this.reason,
  });

  final CoveyQuadrant quadrant;

  /// Explains the proposal to the user.
  final String reason;
}
