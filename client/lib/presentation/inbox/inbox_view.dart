import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _InboxData = ({List<InboxItem> items, List<Context> contexts});

/// Captures and processes InboxItems and manages the Contexts (UC-4).
class InboxView extends StatefulWidget {
  const InboxView({
    super.key,
    required this.gtdService,
    required this.onConvert,
  });

  final GTDService gtdService;

  /// Opens the form that converts the item to a Task.
  final ValueChanged<InboxItem> onConvert;

  @override
  State<InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends LoadedState<InboxView, _InboxData> {
  /// Offered until the user has them (UC-4 6a).
  static const _suggestedContexts = ['@home', '@work', '@phone'];

  @override
  GTDService get observedGtd => widget.gtdService;

  @override
  Future<_InboxData> load() async => (
    items: await widget.gtdService.getUnprocessedItems(),
    contexts: await widget.gtdService.getContexts(),
  );

  Future<void> _delete(InboxItem item) async {
    final confirmed = await confirm(
      context,
      title: 'Delete Inbox item?',
      message: '"${item.text}" will be deleted. This cannot be undone.',
      action: 'Delete',
    );
    if (confirmed && mounted) {
      await runAction(
        context,
        () => widget.gtdService.deleteInboxItem(item.id),
      );
    }
  }

  @override
  Widget buildLoaded(BuildContext context, _InboxData data) => CustomScrollView(
    slivers: [
      _section(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            AddItemField(
              label: 'What is on your mind?',
              buttonLabel: 'Add to Inbox',
              onAdd: widget.gtdService.captureInboxItem,
            ),
            SectionTitle('To process (${data.items.length})'),
            if (data.items.isEmpty)
              const Text('Your Inbox is empty.')
            else
              const Text(
                'Decide for each item: does it require an action? If so, '
                'convert it to a task. Otherwise, delete it.',
              ),
          ],
        ),
      ),
      SliverList.builder(
        itemCount: data.items.length,
        itemBuilder: (_, index) => _centered(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _InboxItemCard(
              item: data.items[index],
              onConvert: () => widget.onConvert(data.items[index]),
              onDelete: () => _delete(data.items[index]),
            ),
          ),
        ),
      ),
      _section(_buildContexts(data.contexts)),
    ],
  );

  Widget _section(Widget child) => SliverToBoxAdapter(
    child: _centered(
      Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: child),
    ),
  );

  Widget _centered(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );

  Widget _buildContexts(List<Context> contexts) {
    final existing = {for (final item in contexts) item.name.toLowerCase()};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const SectionTitle('Contexts'),
        const Text('Where, or with what, can a task be done?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in contexts)
              Chip(
                avatar: const Icon(Icons.alternate_email),
                label: Text(item.name),
              ),
            for (final name in _suggestedContexts)
              if (!existing.contains(name))
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: Text(name),
                  tooltip: 'Add $name',
                  onPressed: () => runAction(
                    context,
                    () => widget.gtdService.createContext(name),
                  ),
                ),
          ],
        ),
        AddItemField(
          label: 'New Context',
          buttonLabel: 'Add Context',
          onAdd: widget.gtdService.createContext,
        ),
      ],
    );
  }
}

class _InboxItemCard extends StatelessWidget {
  const _InboxItemCard({
    required this.item,
    required this.onConvert,
    required this.onDelete,
  });

  final InboxItem item;
  final VoidCallback onConvert;
  final VoidCallback onDelete;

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
                    onPressed: onConvert,
                    child: const Text('Convert to Task'),
                  ),
                  TextButton(onPressed: onDelete, child: const Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
