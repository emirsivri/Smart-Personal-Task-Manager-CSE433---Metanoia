import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _DashboardData = ({
  MissionStatement? statement,
  List<FocusArea> focusAreas,
  List<Task> tasks,
});

/// Overview of the Mission Statement, Focus Areas and tasks (RAD Figure 5).
class DashboardView extends StatefulWidget {
  const DashboardView({
    super.key,
    required this.missionManager,
    required this.taskManager,
    required this.onOpenTask,
    required this.onOpenMission,
    required this.onOpenCoveyView,
    required this.onOpenFocusArea,
  });

  final MissionManager missionManager;
  final TaskManager taskManager;
  final OpenTask onOpenTask;
  final VoidCallback onOpenMission;
  final VoidCallback onOpenCoveyView;

  /// Receives the id of the Focus Area whose tasks are to be shown.
  final ValueChanged<String> onOpenFocusArea;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends LoadedState<DashboardView, _DashboardData> {
  @override
  TaskManager get observedTasks => widget.taskManager;

  @override
  Future<_DashboardData> load() async => (
    statement: await widget.missionManager.getCurrentMissionStatement(),
    focusAreas: sortFocusAreas(await widget.missionManager.getFocusAreas()),
    tasks: await widget.taskManager.findTasks(),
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
