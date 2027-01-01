import 'package:sptm_client/application/task_management/covey_quadrant.dart';
import 'package:sptm_client/application/task_management/priority.dart';
import 'package:sptm_client/application/task_management/task_status.dart';

/// Something to do, linked either to the Mission Statement or to a Focus Area.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.location,
    required this.priority,
    required this.status,
    required this.quadrant,
    required this.nextAction,
    required this.archived,
    required this.missionStatementId,
    required this.focusAreaId,
    required this.sourceAppointmentRef,
  });

  final String id;
  final String title;
  final String description;

  /// In UTC.
  final DateTime? dueDate;
  final String? location;
  final Priority priority;
  final TaskStatus status;

  /// Null while the task is unclassified.
  final CoveyQuadrant? quadrant;
  final bool nextAction;
  final bool archived;

  /// Null if and only if [focusAreaId] is set.
  final String? missionStatementId;
  final String? focusAreaId;

  /// The Appointment that the task was created from, if any.
  final String? sourceAppointmentRef;
}
