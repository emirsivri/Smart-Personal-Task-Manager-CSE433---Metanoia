import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _DetailsData = ({
  Task task,
  String linkLabel,
  List<ChecklistItem> checklistItems,
  double checklistCompletion,
  Duration timeSpent,
});

/// Details of the task that is selected in the matrix.
class TaskDetailsPanel extends StatefulWidget {
  const TaskDetailsPanel({
    super.key,
    required this.taskId,
    required this.missionManager,
    required this.taskManager,
    required this.progressService,
    required this.onMove,
    required this.onOpenTask,
  });

  final String taskId;
  final MissionManager missionManager;
  final TaskManager taskManager;
  final ProgressService progressService;
  final void Function(Task task, CoveyQuadrant quadrant) onMove;
  final OpenTask onOpenTask;

  @override
  State<TaskDetailsPanel> createState() => _TaskDetailsPanelState();
}

class _TaskDetailsPanelState
    extends LoadedState<TaskDetailsPanel, _DetailsData> {
  @override
  ProgressService get observedProgress => widget.progressService;

  @override
  Future<_DetailsData> load() async {
    final task = await widget.taskManager.getTaskById(widget.taskId);
    if (task == null) {
      throw TaskNotFoundException(widget.taskId);
    }
    return (
      task: task,
      linkLabel: linkLabel(task, await widget.missionManager.getFocusAreas()),
      checklistItems: await widget.taskManager.getChecklistItems(task.id),
      checklistCompletion: await widget.progressService.getChecklistCompletion(
        task.id,
      ),
      timeSpent: await widget.progressService.getTotalTimeSpent(task.id),
    );
  }

  Future<void> _toggle(ChecklistItem item) => runAction(context, () async {
    await widget.taskManager.toggleChecklistItem(item.id);
    await reload();
  });

  Future<void> _openTask() async {
    await widget.onOpenTask(widget.taskId);
    // Changes to the checklist are not announced to listeners.
    if (mounted) {
      await reload();
    }
  }

  @override
  Widget buildLoaded(BuildContext context, _DetailsData data) {
    final task = data.task;
    final textTheme = Theme.of(context).textTheme;
    final dueDate = task.dueDate;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('TASK DETAILS', style: textTheme.labelMedium),
          Text(task.title, style: textTheme.titleLarge),
          _Detail('Status', task.status.label),
          _Detail('Quadrant', task.quadrant?.label ?? 'Unclassified'),
          _Detail('Due', dueDate == null ? '—' : formatDateTime(dueDate)),
          _Detail('Linked to', data.linkLabel),
          _Detail('Time spent', formatDuration(data.timeSpent)),
          const SectionTitle('Checklist'),
          Checklist(
            items: data.checklistItems,
            completion: data.checklistCompletion,
            onToggle: task.archived ? null : _toggle,
          ),
          PopupMenuButton<CoveyQuadrant>(
            enabled: !task.archived,
            tooltip: 'Move to another quadrant',
            onSelected: (quadrant) => widget.onMove(task, quadrant),
            itemBuilder: (_) => [
              for (final quadrant in CoveyQuadrant.values)
                PopupMenuItem(
                  value: quadrant,
                  enabled: quadrant != task.quadrant,
                  child: Text(quadrant.label),
                ),
            ],
            child: const InputDecorator(
              decoration: InputDecoration(
                isDense: true,
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              child: Text('Move to quadrant'),
            ),
          ),
          FilledButton.tonal(
            onPressed: _openTask,
            child: const Text('Open Task Details'),
          ),
          Text(
            'Drag a card to another quadrant to reclassify it.',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        Text(value),
      ],
    ),
  );
}
