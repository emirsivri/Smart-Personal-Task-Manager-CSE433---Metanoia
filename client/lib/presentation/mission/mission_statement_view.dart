import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/presentation/mission/focus_area_dialog.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _MissionData = ({
  MissionStatement? statement,
  List<MissionStatementVersion> versions,
  List<FocusArea> focusAreas,
});

/// Creates and edits the Mission Statement and its Focus Areas (UC-1).
class MissionStatementView extends StatefulWidget {
  const MissionStatementView({super.key, required this.missionManager});

  final MissionManager missionManager;

  @override
  State<MissionStatementView> createState() => _MissionStatementViewState();
}

class _MissionStatementViewState
    extends LoadedState<MissionStatementView, _MissionData> {
  final _text = TextEditingController();
  String? _textError;
  var _saving = false;
  var _isTextLoaded = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Future<_MissionData> load() async {
    final manager = widget.missionManager;
    final statement = await manager.getCurrentMissionStatement();
    final versions = await manager.getVersionHistory();
    final focusAreas = await manager.getFocusAreas();
    // Later loads must not overwrite what the user is typing.
    if (mounted && !_isTextLoaded) {
      _isTextLoaded = true;
      _text.text = statement?.currentText ?? '';
    }
    return (
      statement: statement,
      versions: versions,
      focusAreas: sortFocusAreas(focusAreas),
    );
  }

  Future<void> _saveStatement() async {
    setState(() => _saving = true);
    await runAction(context, () async {
      try {
        final saved = await widget.missionManager.saveMissionStatement(
          _text.text,
        );
        await reload();
        if (mounted) {
          _text.text = saved.currentText;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved as version ${saved.currentVersion}')),
          );
        }
      } on MissionValidationException catch (error) {
        if (mounted) {
          setState(() => _textError = error.message);
        }
      }
    });
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  Future<void> _addFocusArea() => showDialog<void>(
    context: context,
    builder: (_) => FocusAreaDialog(
      title: 'Add Focus Area',
      withDescription: true,
      onSave: (name, description) async {
        await widget.missionManager.addFocusArea(name, description);
        await reload();
      },
    ),
  );

  Future<void> _renameFocusArea(FocusArea area) => showDialog<void>(
    context: context,
    builder: (_) => FocusAreaDialog(
      title: 'Rename Focus Area',
      initialName: area.name,
      onSave: (name, _) async {
        await widget.missionManager.renameFocusArea(area.id, name);
        await reload();
      },
    ),
  );

  Future<void> _removeFocusArea(FocusArea area) async {
    final confirmed = await confirm(
      context,
      title: 'Remove Focus Area?',
      message: '"${area.name}" will be removed. This cannot be undone.',
      action: 'Remove',
    );
    if (confirmed && mounted) {
      await runAction(context, () async {
        await widget.missionManager.removeFocusArea(area.id);
        await reload();
      });
    }
  }

  Future<void> _showVersion(int versionNo) => runAction(context, () async {
    final version = await widget.missionManager.getVersion(versionNo);
    if (version == null || !mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text('Version ${version.versionNo}'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text('Saved ${formatDateTime(version.createdAt)} · read-only'),
            SelectableText(version.text),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  });

  @override
  Widget buildLoaded(BuildContext context, _MissionData data) {
    final statement = data.statement;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (statement == null)
                const _ReflectionPrompts()
              else
                SectionTitle(
                  'Your Mission Statement · version '
                  '${statement.currentVersion}, '
                  '${formatDate(statement.lastUpdated)}',
                ),
              TextField(
                controller: _text,
                decoration: InputDecoration(
                  labelText: 'Mission Statement',
                  alignLabelWithHint: true,
                  errorText: _textError,
                ),
                minLines: 4,
                maxLines: 12,
                onChanged: (_) => setState(() => _textError = null),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: _saving ? null : _saveStatement,
                  child: Text(
                    statement == null
                        ? 'Save Mission Statement'
                        : 'Save new version',
                  ),
                ),
              ),
              if (statement != null) ...[
                _buildFocusAreas(data.focusAreas),
                _buildHistory(statement, data.versions),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFocusAreas(List<FocusArea> focusAreas) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Row(
        children: [
          const Expanded(child: SectionTitle('Focus Areas')),
          TextButton.icon(
            onPressed: _addFocusArea,
            icon: const Icon(Icons.add),
            label: const Text('Add Focus Area'),
          ),
        ],
      ),
      if (focusAreas.isEmpty)
        const Text(
          'Focus Areas are the parts of your life that realize your mission, '
          'such as Health or Family.',
        ),
      for (final area in focusAreas)
        Card(
          child: ListTile(
            title: Text(area.name),
            subtitle: area.description.isEmpty ? null : Text(area.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _renameFocusArea(area),
                  tooltip: 'Rename ${area.name}',
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  onPressed: () => _removeFocusArea(area),
                  tooltip: 'Remove ${area.name}',
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _buildHistory(
    MissionStatement statement,
    List<MissionStatementVersion> versions,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      const SectionTitle('Version history'),
      for (final version in versions.reversed)
        Card(
          child: ListTile(
            onTap: () => _showVersion(version.versionNo),
            title: Text(
              version.versionNo == statement.currentVersion
                  ? 'Version ${version.versionNo} (current)'
                  : 'Version ${version.versionNo}',
            ),
            subtitle: Text(
              '${formatDate(version.createdAt)} · ${version.text}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.visibility_outlined),
          ),
        ),
    ],
  );
}

/// Helps first-time users to find their Mission Statement.
class _ReflectionPrompts extends StatelessWidget {
  const _ReflectionPrompts();

  static const _prompts = [
    (
      Icons.favorite_outline,
      'Values',
      'Which principles do you never want to compromise on?',
    ),
    (
      Icons.track_changes,
      'Goals',
      'What do you want to have achieved a few years from now?',
    ),
    (
      Icons.landscape_outlined,
      'Long-term aspirations',
      'Who do you want to be, and for whom do you want to matter?',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      const SectionTitle('Create your Mission Statement'),
      const Text(
        'Take a moment for these questions, then sum up your answers in a few '
        'sentences. You can change them at any time.',
      ),
      for (final (icon, title, question) in _prompts)
        Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(question),
          ),
        ),
    ],
  );
}
