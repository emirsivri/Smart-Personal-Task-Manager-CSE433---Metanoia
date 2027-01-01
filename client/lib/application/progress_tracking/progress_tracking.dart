/// Application layer: `ProgressTracking` subsystem, facade `ProgressService`.
///
/// Allowed dependencies: `TaskManagement` (and `TaskChangedListener`),
/// `LocalStorage`.
library;

export 'progress_calculator.dart';
export 'progress_changed_listener.dart';
export 'progress_exceptions.dart';
export 'progress_report.dart';
export 'progress_service.dart';
export 'progress_summary.dart';
export 'report_generator.dart';
export 'report_period.dart';
export 'time_spent_entry.dart';
