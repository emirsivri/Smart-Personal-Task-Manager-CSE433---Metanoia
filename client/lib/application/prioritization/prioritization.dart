/// Application layer: `Prioritization` subsystem, facade `PrioritizationService`.
///
/// Allowed dependencies: `TaskManagement`, `LocalStorage`.
library;

export 'package:sptm_client/application/task_management/task_management.dart'
    show CoveyQuadrant;

export 'classification_suggestion.dart';
export 'covey_classifier.dart';
export 'default_covey_classifier.dart';
export 'prioritization_exceptions.dart';
export 'prioritization_service.dart';
