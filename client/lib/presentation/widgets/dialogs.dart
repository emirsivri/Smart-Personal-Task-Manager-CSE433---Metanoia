import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';

/// Returns what to tell the user about [error]. Errors that no facade is meant
/// to throw are reported as well.
String describeError(Object error, StackTrace stackTrace) {
  switch (error) {
    case AuthException(:final message) ||
        MissionException(:final message) ||
        GtdException(:final message) ||
        ProgressException(:final message) ||
        WeeklyReviewException(:final message) ||
        TaskException(:final message) ||
        NoPendingSuggestionException(:final message):
      return message;
    default:
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      return 'Something went wrong. Please try again.';
  }
}

/// Runs [action] and explains to the user if it fails.
///
/// Returns whether it succeeded.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } on Object catch (error, stackTrace) {
    final message = describeError(error, stackTrace);
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.error_outline),
          title: const Text('This is not possible'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
    return false;
  }
}

/// Asks the user to confirm something that cannot be undone.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Deletes [task] if the user confirms it.
Future<void> deleteTask(
  BuildContext context,
  TaskManager taskManager,
  Task task,
) async {
  final confirmed = await confirm(
    context,
    title: 'Delete task?',
    message:
        '"${task.title}" will be deleted with its subtasks and checklist. '
        'This cannot be undone.',
    action: 'Delete',
  );
  if (confirmed && context.mounted) {
    await runAction(context, () => taskManager.deleteTask(task.id));
  }
}
