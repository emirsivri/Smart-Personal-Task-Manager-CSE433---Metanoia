import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/covey/quadrant_panel.dart';
import 'package:sptm_client/presentation/covey/task_details_panel.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _CoveyData = ({
  List<FocusArea> focusAreas,
  List<Context> contexts,
  Map<CoveyQuadrant, List<Task>> quadrants,
});

/// Shows the classified tasks in the Covey matrix (RAD Figure 6).
class CoveyQuadrantView extends StatefulWidget {
  const CoveyQuadrantView({
    super.key,
    required this.missionManager,
    required this.taskManager,
    required this.prioritizationService,
    required this.gtdService,
    required this.progressService,
    required this.onOpenTask,
    required this.onOpenTaskList,
  });

  final MissionManager missionManager;
  final TaskManager taskManager;
  final PrioritizationService prioritizationService;
  final GTDService gtdService;
  final ProgressService progressService;
  final OpenTask onOpenTask;
  final VoidCallback onOpenTaskList;

  @override
  State<CoveyQuadrantView> createState() => _CoveyQuadrantViewState();
}

class _CoveyQuadrantViewState
    extends LoadedState<CoveyQuadrantView, _CoveyData> {
  /// From this width on, the task details are shown next to the matrix.
  static const _sidePanelWidth = 740.0;

  /// On lower screens, the view scrolls.
  static const _minHeight = 600.0;

  String? _focusAreaId;
  String? _contextId;
  String? _selectedTaskId;

  @override
  TaskManager get observedTasks => widget.taskManager;

  @override
  GTDService get observedGtd => widget.gtdService;

  @override
  Future<_CoveyData> load() async => (
    focusAreas: sortFocusAreas(await widget.missionManager.getFocusAreas()),
    contexts: await widget.gtdService.getContexts(),
    quadrants: await widget.prioritizationService.getQuadrantView(
      focusAreaId: _focusAreaId,
      contextId: _contextId,
    ),
  );

  Future<void> _move(Task task, CoveyQuadrant quadrant) => runAction(
    context,
    () => widget.prioritizationService.setQuadrant(task.id, quadrant),
  );

  Widget _buildDetails(String taskId) => TaskDetailsPanel(
    key: ValueKey(taskId),
    taskId: taskId,
    missionManager: widget.missionManager,
    taskManager: widget.taskManager,
    progressService: widget.progressService,
    onMove: _move,
    onOpenTask: widget.onOpenTask,
  );

  void _select(Task task, {required bool hasSidePanel}) {
    setState(() => _selectedTaskId = task.id);
    if (!hasSidePanel) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => _buildDetails(task.id),
      );
    }
  }

  @override
  Widget buildLoaded(BuildContext context, _CoveyData data) => LayoutBuilder(
    builder: (context, constraints) {
      final hasSidePanel = constraints.maxWidth >= _sidePanelWidth;
      final padding = hasSidePanel ? 24.0 : 12.0;
      final selected = _selectedTaskId;
      final isSelectedShown = data.quadrants.values.any(
        (tasks) => tasks.any((task) => task.id == selected),
      );
      return SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: SizedBox(
          height: max(_minHeight, constraints.maxHeight - 2 * padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              _buildToolbar(data),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: _buildMatrix(data, hasSidePanel: hasSidePanel),
                    ),
                    if (hasSidePanel)
                      SizedBox(
                        width: 280,
                        child: Card(
                          child: selected != null && isSelectedShown
                              ? _buildDetails(selected)
                              : const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text(
                                      'Select a task to see its details.',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                  ],
                ),
              ),
              const Text(
                'Note: Unclassified tasks are not shown in this view. They '
                'remain in the Task List until a quadrant is assigned.',
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildToolbar(_CoveyData data) => Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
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
          onChanged: (id) {
            setState(() => _focusAreaId = id);
            reload();
          },
        ),
      ),
      ContextFilter(
        contexts: data.contexts,
        selectedId: _contextId,
        onChanged: (id) {
          setState(() => _contextId = id);
          reload();
        },
      ),
      OutlinedButton.icon(
        onPressed: widget.onOpenTaskList,
        icon: const Icon(Icons.checklist),
        label: const Text('Open Task List'),
      ),
    ],
  );

  Widget _buildMatrix(_CoveyData data, {required bool hasSidePanel}) {
    Widget panel(CoveyQuadrant quadrant) => Expanded(
      child: QuadrantPanel(
        quadrant: quadrant,
        tasks: sortTasks(data.quadrants[quadrant]!),
        focusAreas: data.focusAreas,
        selectedTaskId: hasSidePanel ? _selectedTaskId : null,
        onSelect: (task) => _select(task, hasSidePanel: hasSidePanel),
        onDrop: (task) => _move(task, quadrant),
      ),
    );

    Widget row(CoveyQuadrant left, CoveyQuadrant right) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [panel(left), panel(right)],
      ),
    );

    return Column(
      spacing: 12,
      children: [
        row(CoveyQuadrant.q1, CoveyQuadrant.q2),
        row(CoveyQuadrant.q3, CoveyQuadrant.q4),
      ],
    );
  }
}
