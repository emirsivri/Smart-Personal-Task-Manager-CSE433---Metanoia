import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Logs time, or corrects the duration of [entry].
class TimeSpentDialog extends StatefulWidget {
  const TimeSpentDialog({super.key, this.entry, required this.onSave});

  final TimeSpentEntry? entry;

  /// The dialog stays open if this rejects the input.
  final Future<void> Function(DateTime date, Duration duration) onSave;

  @override
  State<TimeSpentDialog> createState() => _TimeSpentDialogState();
}

class _TimeSpentDialogState extends State<TimeSpentDialog> {
  late DateTime _date = widget.entry?.date ?? DateTime.now();
  late final _hours = TextEditingController(
    text: widget.entry?.duration.inHours.toString(),
  );
  late final _minutes = TextEditingController(
    text: widget.entry?.duration.inMinutes.remainder(60).toString(),
  );
  String? _error;
  var _isSaving = false;

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) {
      setState(() => _date = date);
    }
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    _isSaving = true;
    await runAction(context, () async {
      try {
        await widget.onSave(
          _date,
          Duration(
            hours: int.tryParse(_hours.text) ?? 0,
            minutes: int.tryParse(_minutes.text) ?? 0,
          ),
        );
        if (mounted) {
          Navigator.of(context).pop();
        }
      } on ProgressValidationException catch (error) {
        if (mounted) {
          setState(() => _error = error.message);
        }
      }
    });
    _isSaving = false;
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.entry == null;
    final error = _error;
    return AlertDialog(
      scrollable: true,
      title: Text(isNew ? 'Log Time' : 'Edit Time'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          if (isNew)
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(formatDay(_date)),
            )
          else
            Text(formatDay(_date)),
          Row(
            spacing: 12,
            children: [
              Expanded(child: _buildField('Hours', _hours, autofocus: true)),
              Expanded(child: _buildField('Minutes', _minutes)),
            ],
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save Time')),
      ],
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    bool autofocus = false,
  }) => TextField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(3),
    ],
    decoration: InputDecoration(labelText: label),
    onChanged: (_) => setState(() => _error = null),
    onSubmitted: (_) => _save(),
  );
}
