import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/tasks/task_card.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _TaskListData = ({
  MissionStatement? statement,
  List<FocusArea> focusAreas,
  List<Task> tasks,
  List<Context> contexts,
  Map<String, List<Context>> contextsByTask,
});

/// Lists, filters and manages the tasks (UC-2).
class TaskListView extends StatefulWidget {
  const TaskListView({
    super.key,
    required this.missionManager,
    required this.taskManager,
    required this.prioritizationService,
    required this.gtdService,
    required this.onOpenTask,
    required this.onOpenMission,
    this.initialFocusAreaId,
  });

  final MissionManager missionManager;
  final TaskManager taskManager;
  final PrioritizationService prioritizationService;
  final GTDService gtdService;
  final OpenTask onOpenTask;
  final VoidCallback onOpenMission;
  final String? initialFocusAreaId;

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends LoadedState<TaskListView, _TaskListData> {
  late String? _focusAreaId = widget.initialFocusAreaId;
  String? _contextId;
  TaskStatus? _status;
  DateTime? _dueBefore;
  var _showArchived = false;
  var _search = '';

  @override
  TaskManager get observedTasks => widget.taskManager;

  @override
  GTDService get observedGtd => widget.gtdService;

  @override
  Future<_TaskListData> load() async => (
    statement: await widget.missionManager.getCurrentMissionStatement(),
    focusAreas: sortFocusAreas(await widget.missionManager.getFocusAreas()),
    tasks: sortTasks(
      await widget.taskManager.findTasks(
        TaskFilter(
          focusAreaId: _focusAreaId,
          contextId: _contextId,
          status: _status,
          dueBefore: _dueBefore,
          includeArchived: _showArchived,
        ),
      ),
    ),
    contexts: await widget.gtdService.getContexts(),
    contextsByTask: await widget.gtdService.getContextsByTask(),
  );

  void _filter(VoidCallback change) {
    setState(change);
    reload();
  }

  Future<void> _pickDueBefore() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueBefore ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      _filter(() => _dueBefore = date);
    }
  }

  Future<void> _delete(Task task) async {
    final confirmed = await confirm(
      context,
      title: 'Delete task?',
      message:
          '"${task.title}" will be deleted with its subtasks and checklist. '
          'This cannot be undone.',
      action: 'Delete',
    );
    if (confirmed && mounted) {
      await runAction(context, () => widget.taskManager.deleteTask(task.id));
    }
  }

  Future<void> _archive(Task task) async {
    final confirmed = await confirm(
      context,
      title: 'Archive task?',
      message:
          '"${task.title}" can still be viewed, but no longer changed. '
          'This cannot be undone.',
      action: 'Archive',
    );
    if (confirmed && mounted) {
      await runAction(context, () => widget.taskManager.archiveTask(task.id));
    }
  }

  @override
  Widget buildLoaded(BuildContext context, _TaskListData data) {
    final search = _search.trim().toLowerCase();
    final tasks = [
      for (final task in data.tasks)
        if (task.title.toLowerCase().contains(search) ||
            task.description.toLowerCase().contains(search))
          task,
    ];
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                MissionBanner(
                  statement: data.statement,
                  onOpenMission: widget.onOpenMission,
                  compact: true,
                ),
                _buildFilters(data),
              ],
            ),
          ),
        ),
        if (tasks.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No tasks to show.', textAlign: TextAlign.center),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          sliver: SliverList.separated(
            itemCount: tasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, index) => _buildTask(tasks[index], data),
          ),
        ),
      ],
    );
  }

  Widget _buildTask(Task task, _TaskListData data) {
    final manager = widget.taskManager;
    return TaskCard(
      key: ValueKey(task.id),
      task: task,
      linkLabel: linkLabel(task, data.focusAreas),
      contexts: data.contextsByTask[task.id] ?? const [],
      nextStatuses: manager.allowedNextStatuses(task),
      onOpen: () => widget.onOpenTask(task.id),
      onChangeStatus: (status) =>
          runAction(context, () => manager.changeStatus(task.id, status)),
      onClassify: task.archived
          ? null
          : () => classifyTask(context, widget.prioritizationService, task),
      onArchive: manager.canArchive(task) ? () => _archive(task) : null,
      onDelete: () => _delete(task),
    );
  }

  Widget _buildFilters(_TaskListData data) {
    final dueBefore = _dueBefore;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 240,
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Search tasks',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (text) => setState(() => _search = text),
          ),
        ),
        SizedBox(
          width: 200,
          child: DropdownButtonFormField<String?>(
            initialValue: _focusAreaId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Focus Area',
              isDense: true,
            ),
            items: [
              const DropdownMenuItem(child: Text('All')),
              for (final area in data.focusAreas)
                DropdownMenuItem(
                  value: area.id,
                  child: Text(area.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) => _filter(() => _focusAreaId = id),
          ),
        ),
        ContextFilter(
          contexts: data.contexts,
          selectedId: _contextId,
          onChanged: (id) => _filter(() => _contextId = id),
        ),
        SizedBox(
          width: 160,
          child: DropdownButtonFormField<TaskStatus?>(
            initialValue: _status,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Status',
              isDense: true,
            ),
            items: [
              const DropdownMenuItem(child: Text('All')),
              for (final status in TaskStatus.values)
                DropdownMenuItem(value: status, child: Text(status.label)),
            ],
            onChanged: (status) => _filter(() => _status = status),
          ),
        ),
        InputChip(
          avatar: const Icon(Icons.event),
          label: Text(
            dueBefore == null
                ? 'Due before…'
                : 'Due before ${formatDate(dueBefore)}',
          ),
          onPressed: _pickDueBefore,
          onDeleted: dueBefore == null
              ? null
              : () => _filter(() => _dueBefore = null),
          deleteButtonTooltipMessage: 'Clear due date filter',
        ),
        FilterChip(
          label: const Text('Show Archived'),
          selected: _showArchived,
          onSelected: (selected) => _filter(() => _showArchived = selected),
        ),
      ],
    );
  }
}
