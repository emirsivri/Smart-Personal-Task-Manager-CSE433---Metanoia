import 'package:sptm_client/application/task_management/task_status.dart';

class Subtask {
  const Subtask({
    required this.id,
    required this.taskId,
    required this.title,
    required this.status,
    required this.position,
  });

  final String id;
  final String taskId;
  final String title;
  final TaskStatus status;

  /// Counts from 0.
  final int position;
}
