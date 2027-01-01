import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// An overdue or deferred task and what can be decided about it.
class ReviewTaskCard extends StatelessWidget {
  const ReviewTaskCard({
    super.key,
    required this.task,
    required this.taskManager,
    required this.onOpenTask,
  });

  final Task task;
  final TaskManager taskManager;
  final OpenTask onOpenTask;

  Future<void> _changeStatus(BuildContext context, TaskStatus status) =>
      runAction(context, () => taskManager.changeStatus(task.id, status));

  @override
  Widget build(BuildContext context) {
    final dueDate = task.dueDate;
    final isDeferred = task.status == TaskStatus.deferred;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Task ${task.title}',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(task.title, style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  isDeferred
                      ? const LabelBadge(Icons.pause_circle_outline, 'Deferred')
                      : const LabelBadge(Icons.warning_amber, 'Overdue'),
                  if (dueDate != null)
                    LabelBadge(Icons.event, 'Due ${formatDateTime(dueDate)}'),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    onPressed: () => onOpenTask(task.id),
                    child: const Text('Open or reschedule'),
                  ),
                  if (isDeferred)
                    OutlinedButton(
                      onPressed: () =>
                          _changeStatus(context, TaskStatus.inProgress),
                      child: const Text('Resume'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () =>
                          _changeStatus(context, TaskStatus.deferred),
                      child: const Text('Defer'),
                    ),
                  TextButton(
                    onPressed: () => deleteTask(context, taskManager, task),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
