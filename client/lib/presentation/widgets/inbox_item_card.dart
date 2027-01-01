import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/presentation/widgets/dialogs.dart';
import 'package:sptm_client/presentation/widgets/labels.dart';

/// One unprocessed InboxItem, which can be converted or deleted.
class InboxItemCard extends StatelessWidget {
  const InboxItemCard({
    super.key,
    required this.item,
    required this.gtdService,
    required this.onConvert,
  });

  final InboxItem item;
  final GTDService gtdService;

  /// Opens the form that converts the item to a Task.
  final ValueChanged<InboxItem> onConvert;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await confirm(
      context,
      title: 'Delete Inbox item?',
      message: '"${item.text}" will be deleted. This cannot be undone.',
      action: 'Delete',
    );
    if (confirmed && context.mounted) {
      await runAction(context, () => gtdService.deleteInboxItem(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Inbox item ${item.text}',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(item.text, style: textTheme.titleMedium),
              Text(
                'Captured ${formatDateTime(item.capturedOn)}',
                style: textTheme.bodySmall,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    onPressed: () => onConvert(item),
                    child: const Text('Convert to Task'),
                  ),
                  TextButton(
                    onPressed: () => _delete(context),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
