import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/dialogs.dart';

/// A text field for appending one item after the other to a list.
class AddItemField extends StatefulWidget {
  const AddItemField({
    super.key,
    required this.label,
    required this.buttonLabel,
    required this.onAdd,
  });

  final String label;
  final String buttonLabel;
  final Future<void> Function(String text) onAdd;

  @override
  State<AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<AddItemField> {
  final _text = TextEditingController();
  final _focusNode = FocusNode();
  String? _error;
  var _isAdding = false;

  @override
  void dispose() {
    _text.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_isAdding) {
      return;
    }
    _isAdding = true;
    await runAction(context, () async {
      try {
        await widget.onAdd(_text.text);
        if (mounted) {
          _text.clear();
          _focusNode.requestFocus();
        }
      } on TaskValidationException {
        if (mounted) {
          setState(() => _error = 'Enter a text.');
        }
      } on GtdValidationException catch (error) {
        if (mounted) {
          setState(() => _error = error.message);
        }
      }
    });
    _isAdding = false;
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Expanded(
        child: TextField(
          controller: _text,
          focusNode: _focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: _error,
            isDense: true,
          ),
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _add(),
        ),
      ),
      OutlinedButton(onPressed: _add, child: Text(widget.buttonLabel)),
    ],
  );
}
