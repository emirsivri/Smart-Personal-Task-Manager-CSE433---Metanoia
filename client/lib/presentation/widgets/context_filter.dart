import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';

/// Chooses the Context that the shown tasks must have, or null for all tasks.
class ContextFilter extends StatelessWidget {
  const ContextFilter({
    super.key,
    required this.contexts,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Context> contexts;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 200,
    child: DropdownButtonFormField<String?>(
      initialValue: selectedId,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Context', isDense: true),
      items: [
        const DropdownMenuItem(child: Text('All')),
        for (final item in contexts)
          DropdownMenuItem(
            value: item.id,
            child: Text(item.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    ),
  );
}
