import 'package:sptm_client/application/prioritization/classification_suggestion.dart';
import 'package:sptm_client/application/task_management/task_management.dart';

/// Strategy that decides to which quadrant a task belongs.
abstract interface class CoveyClassifier {
  bool isUrgent(Task task);

  bool isImportant(Task task);

  CoveyQuadrant classify(Task task);

  /// Returns the result of [classify] together with the reason for it.
  ClassificationSuggestion suggest(Task task);
}
