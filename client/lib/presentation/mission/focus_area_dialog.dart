import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Asks for the properties of a Focus Area and saves them.
class FocusAreaDialog extends StatefulWidget {
  const FocusAreaDialog({
    super.key,
    required this.title,
    this.initialName = '',
    this.withDescription = false,
    required this.onSave,
  });

  final String title;
  final String initialName;
  final bool withDescription;

  /// The dialog stays open if this rejects the input.
  final Future<void> Function(String name, String description) onSave;

  @override
  State<FocusAreaDialog> createState() => _FocusAreaDialogState();
}

class _FocusAreaDialogState extends State<FocusAreaDialog> {
  late final _name = TextEditingController(text: widget.initialName);
  final _description = TextEditingController();
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await runAction(context, () async {
      try {
        await widget.onSave(_name.text, _description.text);
      } on MissionValidationException catch (error) {
        if (mounted) {
          setState(() => _nameError = error.message);
        }
      }
    });
    if (saved && _nameError == null && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const SizedBox.shrink(),
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Name',
              errorText: _nameError,
            ),
            onChanged: (_) => setState(() => _nameError = null),
            onSubmitted: (_) => _save(),
          ),
          if (widget.withDescription)
            TextField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
              minLines: 2,
              maxLines: 4,
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
