import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/labels.dart';

/// The ChecklistItems of a task with the share of completed ones.
class Checklist extends StatelessWidget {
  const Checklist({
    super.key,
    required this.items,
    required this.completion,
    required this.onToggle,
  });

  final List<ChecklistItem> items;

  /// From 0 to 1.
  final double completion;

  /// Null if the items cannot be changed.
  final ValueChanged<ChecklistItem>? onToggle;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text('No checklist items.');
    }
    final onToggle = this.onToggle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: LinearProgressIndicator(value: completion),
              ),
            ),
            Text('${formatPercentage(completion)} complete'),
          ],
        ),
        for (final item in items)
          CheckboxListTile(
            value: item.done,
            onChanged: onToggle == null ? null : (_) => onToggle(item),
            title: Text(item.text),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
      ],
    );
  }
}
