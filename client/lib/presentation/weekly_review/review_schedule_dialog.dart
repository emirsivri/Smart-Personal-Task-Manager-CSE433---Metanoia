import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Edits the day, time and reminder of the Weekly Review.
class ReviewScheduleDialog extends StatefulWidget {
  const ReviewScheduleDialog({
    super.key,
    required this.weeklyReviewService,
    required this.schedule,
  });

  final WeeklyReviewService weeklyReviewService;
  final ReviewSchedule schedule;

  @override
  State<ReviewScheduleDialog> createState() => _ReviewScheduleDialogState();
}

class _ReviewScheduleDialogState extends State<ReviewScheduleDialog> {
  late var _day = widget.schedule.day;
  late var _time = TimeOfDay(
    hour: widget.schedule.hour,
    minute: widget.schedule.minute,
  );
  late var _reminderEnabled = widget.schedule.reminderEnabled;
  var _isSaving = false;

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null && mounted) {
      setState(() => _time = time);
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final isSaved = await runAction(
      context,
      () => widget.weeklyReviewService.setReviewSchedule(
        _day,
        _time.hour,
        _time.minute,
        _reminderEnabled,
      ),
    );
    if (!mounted) {
      return;
    }
    if (isSaved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Edit schedule'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        DropdownButtonFormField<DayOfWeek>(
          initialValue: _day,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Day'),
          items: [
            for (final day in DayOfWeek.values)
              DropdownMenuItem(value: day, child: Text(day.label)),
          ],
          onChanged: (day) => setState(() => _day = day ?? _day),
        ),
        OutlinedButton.icon(
          onPressed: _pickTime,
          icon: const Icon(Icons.schedule),
          label: Text('Time: ${formatTime(_time.hour, _time.minute)}'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reminder'),
          subtitle: const Text('Shown on the Dashboard when a review is due'),
          value: _reminderEnabled,
          onChanged: (enabled) => setState(() => _reminderEnabled = enabled),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _isSaving ? null : _save,
        child: const Text('Save Schedule'),
      ),
    ],
  );
}
