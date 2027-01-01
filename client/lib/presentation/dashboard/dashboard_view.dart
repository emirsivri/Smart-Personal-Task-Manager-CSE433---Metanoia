import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/presentation/dashboard/sync_status_card.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _DashboardData = ({
  MissionStatement? statement,
  List<FocusArea> focusAreas,
  List<Task> tasks,
  List<Task> nextActions,
  List<Context> contexts,
  Map<String, List<Context>> contextsByTask,
  int inboxCount,
  ReviewSchedule reviewSchedule,
  bool isReviewDue,
});

/// Overview of the Mission Statement, Focus Areas and tasks (RAD Figure 5).
class DashboardView extends StatefulWidget {
  const DashboardView({
    super.key,
    required this.missionManager,
    required this.taskManager,
    required this.gtdService,
    required this.weeklyReviewService,
    required this.authService,
    required this.onOpenTask,
    required this.onOpenMission,
    required this.onOpenCoveyView,
    required this.onOpenFocusArea,
    required this.onStartReview,
  });

  final MissionManager missionManager;
  final TaskManager taskManager;
  final GTDService gtdService;
  final WeeklyReviewService weeklyReviewService;
  final AuthService authService;
  final OpenTask onOpenTask;
  final VoidCallback onOpenMission;
  final VoidCallback onOpenCoveyView;

  /// Receives the id of the Focus Area whose tasks are to be shown.
  final ValueChanged<String> onOpenFocusArea;
  final VoidCallback onStartReview;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends LoadedState<DashboardView, _DashboardData> {
  /// Restricts the Next Actions.
  String? _contextId;

  @override
  TaskManager get observedTasks => widget.taskManager;

  @override
  GTDService get observedGtd => widget.gtdService;

  @override
  WeeklyReviewService get observedReview => widget.weeklyReviewService;

  @override
  Future<_DashboardData> load() async => (
    statement: await widget.missionManager.getCurrentMissionStatement(),
    focusAreas: sortFocusAreas(await widget.missionManager.getFocusAreas()),
    tasks: await widget.taskManager.findTasks(),
    nextActions: sortTasks(await widget.gtdService.getNextActions(_contextId)),
    contexts: await widget.gtdService.getContexts(),
    contextsByTask: await widget.gtdService.getContextsByTask(),
    inboxCount: (await widget.gtdService.getUnprocessedItems()).length,
    reviewSchedule: await widget.weeklyReviewService.getReviewSchedule(),
    isReviewDue: await widget.weeklyReviewService.isReviewReminderDue(),
  );

  @override
  Widget buildLoaded(
    BuildContext context,
    _DashboardData data,
  ) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        MissionBanner(
          statement: data.statement,
          onOpenMission: widget.onOpenMission,
        ),
        SyncStatusCard(authService: widget.authService),
        if (data.isReviewDue)
          _ReviewReminder(
            schedule: data.reviewSchedule,
            inboxCount: data.inboxCount,
            onStart: widget.onStartReview,
          ),
        const SizedBox(height: 4),
        const SectionTitle('Focus Areas'),
        if (data.focusAreas.isEmpty)
          const Text('No Focus Areas yet. Add them under Mission Statement.')
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final area in data.focusAreas)
                _FocusAreaCard(
                  focusArea: area,
                  activeTaskCount: data.tasks
                      .where(
                        (task) =>
                            task.focusAreaId == area.id &&
                            task.status != TaskStatus.completed,
                      )
                      .length,
                  onTap: () => widget.onOpenFocusArea(area.id),
                ),
            ],
          ),
        const SizedBox(height: 4),
        _NextActionsCard(
          tasks: data.nextActions,
          contextsByTask: data.contextsByTask,
          filter: ContextFilter(
            contexts: data.contexts,
            selectedId: _contextId,
            onChanged: (id) {
              setState(() => _contextId = id);
              reload();
            },
          ),
          onOpenTask: widget.onOpenTask,
        ),
        const SizedBox(height: 4),
        const SectionTitle('Task Summary'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final status in TaskStatus.values)
              _Counter(
                label: status.label,
                count: data.tasks.where((task) => task.status == status).length,
              ),
          ],
        ),
        const SizedBox(height: 4),
        const SectionTitle('Quick actions'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.tonalIcon(
              onPressed: widget.onOpenTask,
              icon: const Icon(Icons.add),
              label: const Text('Add a task'),
            ),
            OutlinedButton.icon(
              onPressed: widget.onOpenCoveyView,
              icon: const Icon(Icons.grid_view),
              label: const Text('Open Covey View'),
            ),
            OutlinedButton.icon(
              onPressed: widget.onOpenMission,
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Open Mission Statement'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ReviewReminder extends StatelessWidget {
  const _ReviewReminder({
    required this.schedule,
    required this.inboxCount,
    required this.onStart,
  });

  final ReviewSchedule schedule;
  final int inboxCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final time = formatTime(schedule.hour, schedule.minute);
    final items = inboxCount == 1 ? 'Inbox item' : 'Inbox items';
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Weekly Review reminder',
      child: Card(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Text(
                'Weekly Review due ${schedule.day.label} $time · '
                '$inboxCount unprocessed $items',
              ),
              FilledButton(
                onPressed: onStart,
                child: const Text('Start review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextActionsCard extends StatelessWidget {
  const _NextActionsCard({
    required this.tasks,
    required this.contextsByTask,
    required this.filter,
    required this.onOpenTask,
  });

  final List<Task> tasks;
  final Map<String, List<Context>> contextsByTask;
  final Widget filter;
  final OpenTask onOpenTask;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'Next Actions',
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [const SectionTitle('Next Actions'), filter],
              ),
            ),
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No next actions. Mark a task as Next Action to see it here.',
                ),
              ),
            for (final task in tasks) _buildTask(task),
          ],
        ),
      ),
    ),
  );

  Widget _buildTask(Task task) {
    final dueDate = task.dueDate;
    final badges = [
      for (final item in contextsByTask[task.id] ?? const <Context>[])
        LabelBadge(Icons.alternate_email, item.name),
      if (dueDate != null)
        LabelBadge(Icons.event, 'Due ${formatDateTime(dueDate)}'),
    ];
    return ListTile(
      key: ValueKey(task.id),
      onTap: () => onOpenTask(task.id),
      title: Text(task.title),
      subtitle: badges.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(spacing: 8, runSpacing: 8, children: badges),
            ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _FocusAreaCard extends StatelessWidget {
  const _FocusAreaCard({
    required this.focusArea,
    required this.activeTaskCount,
    required this.onTap,
  });

  final FocusArea focusArea;
  final int activeTaskCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = activeTaskCount == 1
        ? '1 active task'
        : '$activeTaskCount active tasks';
    return Semantics(
      button: true,
      label: 'Focus Area ${focusArea.name}, $count',
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: 220,
        child: Card(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    focusArea.name,
                    style: textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(count, style: textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label: $count',
      excludeSemantics: true,
      child: SizedBox(
        width: 132,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 4,
              children: [
                Text('$count', style: textTheme.headlineMedium),
                Text(label, style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
