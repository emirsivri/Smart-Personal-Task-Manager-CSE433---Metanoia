import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// One task in the Task List with its actions. Actions that are null are not
/// offered.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.linkLabel,
    required this.contexts,
    required this.nextStatuses,
    required this.onOpen,
    required this.onChangeStatus,
    required this.onClassify,
    required this.onArchive,
    required this.onDelete,
  });

  final Task task;
  final String linkLabel;
  final List<Context> contexts;
  final Set<TaskStatus> nextStatuses;
  final VoidCallback onOpen;
  final ValueChanged<TaskStatus> onChangeStatus;
  final VoidCallback? onClassify;
  final VoidCallback? onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dueDate = task.dueDate;
    final onClassify = this.onClassify;
    final onArchive = this.onArchive;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Task ${task.title}',
      child: Card(
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(task.title, style: textTheme.titleMedium),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          LabelBadge(Icons.flag_outlined, linkLabel),
                          LabelBadge(
                            Icons.priority_high,
                            '${task.priority.label} priority',
                          ),
                          LabelBadge(
                            Icons.grid_view,
                            task.quadrant?.shortLabel ?? 'Unclassified',
                          ),
                          if (dueDate != null)
                            LabelBadge(
                              Icons.event,
                              'Due ${formatDateTime(dueDate)}',
                            ),
                          for (final item in contexts)
                            LabelBadge(Icons.alternate_email, item.name),
                          if (task.nextAction)
                            const LabelBadge(Icons.bolt, 'Next Action'),
                          if (task.archived)
                            const LabelBadge(
                              Icons.archive_outlined,
                              'Archived',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<TaskStatus>(
                  enabled: nextStatuses.isNotEmpty,
                  tooltip: 'Change status',
                  onSelected: onChangeStatus,
                  itemBuilder: (_) => [
                    for (final status in nextStatuses)
                      PopupMenuItem(
                        value: status,
                        child: Text('Change to ${status.label}'),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(task.status.label, style: textTheme.labelLarge),
                        if (nextStatuses.isNotEmpty)
                          const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Task actions',
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: onOpen,
                      child: Text(task.archived ? 'View' : 'Edit'),
                    ),
                    if (onClassify != null)
                      PopupMenuItem(
                        value: onClassify,
                        child: const Text('Classify'),
                      ),
                    if (onArchive != null)
                      PopupMenuItem(
                        value: onArchive,
                        child: const Text('Archive'),
                      ),
                    PopupMenuItem(value: onDelete, child: const Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
