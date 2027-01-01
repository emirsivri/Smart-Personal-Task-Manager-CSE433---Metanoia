import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Captures one thought into the Inbox from anywhere in the app (UC-4).
class CaptureDialog extends StatefulWidget {
  const CaptureDialog({super.key, required this.gtdService});

  final GTDService gtdService;

  @override
  State<CaptureDialog> createState() => _CaptureDialogState();
}

class _CaptureDialogState extends State<CaptureDialog> {
  final _text = TextEditingController();
  String? _error;
  var _isSaving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (_isSaving) {
      return;
    }
    _isSaving = true;
    await runAction(context, () async {
      try {
        await widget.gtdService.captureInboxItem(_text.text);
        if (mounted) {
          Navigator.of(context).pop();
        }
      } on GtdValidationException catch (error) {
        if (mounted) {
          setState(() => _error = error.message);
        }
      }
    });
    _isSaving = false;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Capture to Inbox'),
    content: SizedBox(
      width: 400,
      child: Padding(
        // Leaves room for the floating label.
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: _text,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'What is on your mind?',
            errorText: _error,
          ),
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _capture(),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _capture, child: const Text('Add to Inbox')),
    ],
  );
}
