import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/presentation/tasks/time_spent_dialog.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _TimeSpentData = ({List<TimeSpentEntry> entries, Duration total});

/// Lists and edits the TimeSpentEntries of a task, which are stored at once.
class TimeSpentSection extends StatefulWidget {
  const TimeSpentSection({
    super.key,
    required this.progressService,
    required this.taskId,
    required this.isEditable,
  });

  final ProgressService progressService;
  final String taskId;
  final bool isEditable;

  @override
  State<TimeSpentSection> createState() => _TimeSpentSectionState();
}

class _TimeSpentSectionState
    extends LoadedState<TimeSpentSection, _TimeSpentData> {
  @override
  ProgressService get observedProgress => widget.progressService;

  @override
  Future<_TimeSpentData> load() async => (
    entries: await widget.progressService.getTimeSpentEntries(widget.taskId),
    total: await widget.progressService.getTotalTimeSpent(widget.taskId),
  );

  Future<void> _add() => showDialog<void>(
    context: context,
    builder: (_) => TimeSpentDialog(
      onSave: (date, duration) => widget.progressService.addTimeSpentEntry(
        widget.taskId,
        date,
        duration,
      ),
    ),
  );

  Future<void> _edit(TimeSpentEntry entry) => showDialog<void>(
    context: context,
    builder: (_) => TimeSpentDialog(
      entry: entry,
      onSave: (_, duration) =>
          widget.progressService.editTimeSpentEntry(entry.id, duration),
    ),
  );

  Future<void> _delete(TimeSpentEntry entry) async {
    final confirmed = await confirm(
      context,
      title: 'Delete time entry?',
      message:
          '${formatDuration(entry.duration)} on ${formatDay(entry.date)} will '
          'be deleted. This cannot be undone.',
      action: 'Delete',
    );
    if (confirmed && mounted) {
      await runAction(
        context,
        () => widget.progressService.deleteTimeSpentEntry(entry.id),
      );
    }
  }

  @override
  Widget buildLoaded(BuildContext context, _TimeSpentData data) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      const SectionTitle('Time Spent'),
      Text('Total: ${formatDuration(data.total)}'),
      for (final entry in data.entries) _buildEntry(entry),
      if (widget.isEditable)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.more_time),
            label: const Text('Log Time'),
          ),
        ),
    ],
  );

  Widget _buildEntry(TimeSpentEntry entry) {
    final day = formatDay(entry.date);
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Wrap(
              spacing: 12,
              children: [Text(day), Text(formatDuration(entry.duration))],
            ),
          ),
        ),
        if (widget.isEditable) ...[
          IconButton(
            onPressed: () => _edit(entry),
            tooltip: 'Edit time of $day',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () => _delete(entry),
            tooltip: 'Delete time of $day',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ],
    );
  }
}
