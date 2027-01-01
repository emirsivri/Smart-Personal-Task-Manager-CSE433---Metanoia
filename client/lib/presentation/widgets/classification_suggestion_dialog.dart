import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/dialogs.dart';
import 'package:sptm_client/presentation/widgets/labels.dart';

/// Suggests a quadrant for [task] and lets the user respond (UC-3).
Future<void> classifyTask(
  BuildContext context,
  PrioritizationService prioritizationService,
  Task task,
) async {
  await runAction(context, () async {
    final suggestion = await prioritizationService.suggestQuadrant(task.id);
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => ClassificationSuggestionDialog(
          prioritizationService: prioritizationService,
          task: task,
          suggestion: suggestion,
        ),
      );
    }
  });
}

/// Nothing is stored unless the user accepts or chooses a quadrant.
class ClassificationSuggestionDialog extends StatefulWidget {
  const ClassificationSuggestionDialog({
    super.key,
    required this.prioritizationService,
    required this.task,
    required this.suggestion,
  });

  final PrioritizationService prioritizationService;
  final Task task;
  final ClassificationSuggestion suggestion;

  @override
  State<ClassificationSuggestionDialog> createState() =>
      _ClassificationSuggestionDialogState();
}

class _ClassificationSuggestionDialogState
    extends State<ClassificationSuggestionDialog> {
  var _choosing = false;

  Future<void> _apply(Future<void> Function() change) async {
    if (await runAction(context, change) && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.prioritizationService;
    final taskId = widget.task.id;
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      scrollable: true,
      title: Text(_choosing ? 'Choose a quadrant' : 'Suggested quadrant'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(widget.task.title, style: textTheme.titleMedium),
          if (_choosing)
            for (final quadrant in CoveyQuadrant.values)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () =>
                      _apply(() => service.setQuadrant(taskId, quadrant)),
                  child: Text(quadrant.label),
                ),
              )
          else ...[
            Text(widget.suggestion.quadrant.label, style: textTheme.titleLarge),
            Text(widget.suggestion.reason),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Skip'),
        ),
        if (!_choosing) ...[
          TextButton(
            onPressed: () => setState(() => _choosing = true),
            child: const Text('Choose Another'),
          ),
          FilledButton(
            onPressed: () => _apply(() => service.acceptSuggestion(taskId)),
            child: const Text('Accept'),
          ),
        ],
      ],
    );
  }
}
