import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// One quadrant of the matrix. Tasks of other quadrants can be dropped on it.
class QuadrantPanel extends StatelessWidget {
  const QuadrantPanel({
    super.key,
    required this.quadrant,
    required this.tasks,
    required this.focusAreas,
    required this.selectedTaskId,
    required this.onSelect,
    required this.onDrop,
  });

  final CoveyQuadrant quadrant;
  final List<Task> tasks;
  final List<FocusArea> focusAreas;
  final String? selectedTaskId;
  final ValueChanged<Task> onSelect;
  final ValueChanged<Task> onDrop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (headerColor, onHeaderColor) = switch (quadrant) {
      CoveyQuadrant.q1 => (colors.errorContainer, colors.onErrorContainer),
      CoveyQuadrant.q2 => (colors.primaryContainer, colors.onPrimaryContainer),
      CoveyQuadrant.q3 => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      CoveyQuadrant.q4 => (colors.surfaceContainerHighest, colors.onSurface),
    };
    final count = tasks.length == 1 ? '1 task' : '${tasks.length} tasks';
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: '${quadrant.label}, $count',
      child: DragTarget<Task>(
        onWillAcceptWithDetails: (details) => details.data.quadrant != quadrant,
        onAcceptWithDetails: (details) => onDrop(details.data),
        builder: (context, candidates, _) => Card(
          color: candidates.isEmpty ? null : headerColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: ColoredBox(
                  color: headerColor,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: Text(
                            quadrant.label,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: onHeaderColor,
                            ),
                          ),
                        ),
                        Text(
                          '${tasks.length}',
                          style: TextStyle(color: onHeaderColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) => _buildTask(tasks[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTask(Task task) => LayoutBuilder(
    builder: (context, constraints) {
      final card = _QuadrantTaskCard(
        task: task,
        linkLabel: linkLabel(task, focusAreas),
        isSelected: task.id == selectedTaskId,
        onTap: () => onSelect(task),
      );
      final feedback = Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(width: constraints.maxWidth, child: card),
      );
      final placeholder = Opacity(opacity: 0.4, child: card);
      // With touch, an immediate drag would prevent scrolling.
      return switch (Theme.of(context).platform) {
        TargetPlatform.android ||
        TargetPlatform.iOS => LongPressDraggable<Task>(
          data: task,
          feedback: feedback,
          childWhenDragging: placeholder,
          child: card,
        ),
        _ => Draggable<Task>(
          data: task,
          feedback: feedback,
          childWhenDragging: placeholder,
          child: card,
        ),
      };
    },
  );
}

class _QuadrantTaskCard extends StatelessWidget {
  const _QuadrantTaskCard({
    required this.task,
    required this.linkLabel,
    required this.isSelected,
    required this.onTap,
  });

  final Task task;
  final String linkLabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueDate = task.dueDate;
    final details = dueDate == null
        ? linkLabel
        : 'Due ${formatDateTime(dueDate)}';
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Task ${task.title}, $details',
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? BorderSide(color: theme.colorScheme.primary, width: 2)
              : BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(task.title, style: theme.textTheme.titleSmall),
                Text(details, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
