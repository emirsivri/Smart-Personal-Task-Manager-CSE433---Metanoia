import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/presentation/widgets/labels.dart';

/// Keeps the Mission Statement in sight (DG-7).
///
/// The compact variant is shortened to one line until it is tapped.
class MissionBanner extends StatefulWidget {
  const MissionBanner({
    super.key,
    required this.statement,
    required this.onOpenMission,
    this.compact = false,
  });

  /// Null if the user has not written one yet.
  final MissionStatement? statement;

  /// Opens the view in which the statement is created and edited.
  final VoidCallback onOpenMission;
  final bool compact;

  @override
  State<MissionBanner> createState() => _MissionBannerState();
}

class _MissionBannerState extends State<MissionBanner> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final statement = widget.statement;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Mission Statement',
      child: Card(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: statement == null
            ? _buildMissing(context)
            : widget.compact
            ? _buildCompact(context, statement)
            : _buildFull(context, statement),
      ),
    );
  }

  Widget _buildMissing(BuildContext context) => Padding(
    padding: EdgeInsets.all(widget.compact ? 12 : 20),
    child: Wrap(
      spacing: 16,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          widget.compact
              ? 'Tasks serve your Mission Statement. Write it first.'
              : 'What do you want your life and work to stand for? Your tasks '
                    'will be linked to your Mission Statement.',
        ),
        FilledButton(
          onPressed: widget.onOpenMission,
          child: const Text('Create your Mission Statement'),
        ),
      ],
    ),
  );

  Widget _buildCompact(BuildContext context, MissionStatement statement) =>
      InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              const Icon(Icons.flag_outlined, size: 20),
              Expanded(
                child: Text(
                  statement.currentText,
                  maxLines: _expanded ? null : 1,
                  overflow: _expanded ? null : TextOverflow.ellipsis,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            ],
          ),
        ),
      );

  Widget _buildFull(BuildContext context, MissionStatement statement) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                // The banner itself is already labelled for screen readers.
                ExcludeSemantics(
                  child: Text(
                    'MISSION STATEMENT',
                    style: textTheme.labelMedium,
                  ),
                ),
                Text(
                  statement.currentText,
                  style: textTheme.titleLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'Version ${statement.currentVersion} · '
                  'updated ${formatDate(statement.lastUpdated)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: widget.onOpenMission,
            child: const Text('Edit', semanticsLabel: 'Edit Mission Statement'),
          ),
        ],
      ),
    );
  }
}
