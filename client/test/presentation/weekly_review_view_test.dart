import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/tasks/tasks.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> prepare(AppServices services) async {
    final missions = services.missionManager;
    await missions.saveMissionStatement('Live well');
    final health = await missions.addFocusArea('Health');
    await missions.addFocusArea('English');
    await services.gtdService.captureInboxItem('Call Sam');
    await services.gtdService.captureInboxItem('Old note');
    final past = DateTime(2020, 5, 4, 10, 30);
    await createTask(services, 'Pay rent', dueDate: past);
    await createTask(services, 'Learn piano', status: TaskStatus.deferred);
    final run = await createTask(
      services,
      'Run',
      focusAreaId: health.id,
      dueDate: past,
      status: TaskStatus.completed,
    );
    await services.progressService.addTimeSpentEntry(
      run.id,
      DateTime.now(),
      const Duration(minutes: 90),
    );
  }

  Finder inCard(String title, String text) => find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
    matching: find.text(text),
  );

  for (final window in [wideWindow, phoneWindow, const Size(320, 640)]) {
    testWidgets('UC-7: guides through the four steps in a window of $window', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await AppHarness.start(
        tester,
        window: window,
        prepare: prepare,
      );
      await app.goTo('Weekly Review');
      expect(find.text('Not reviewed yet'), findsOneWidget);
      expect(find.text('Every Sunday at 19:00 · Reminder On'), findsOneWidget);
      await app.tapText('Start Weekly Review');

      // Step 1: the Inbox.
      expect(find.text('Step 1 of 4'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
      await app.tap(inCard('Old note', 'Delete'));
      await app.tap(find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text('Old note'), findsNothing);
      await app.tapText('Convert to Task');
      expect(find.byType(TaskFormView), findsOneWidget);
      await app.choose('Linked to', 'Mission Statement');
      await app.tapText('Save Task');
      await app.tapText('Skip');
      expect(find.text('Inbox is empty'), findsOneWidget);
      await app.tapText('Next Step');

      // Step 2: the tasks.
      expect(find.text('Overdue & Deferred Tasks'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Run'), findsNothing);
      await app.tap(inCard('Pay rent', 'Defer'));
      expect(find.text('Overdue'), findsNothing);
      await app.tap(inCard('Learn piano', 'Resume'));
      expect(find.text('Learn piano'), findsNothing);
      await app.tapText('Open or reschedule');
      expect(find.byType(TaskFormView), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await app.tapText('Delete');
      await app.tapText('Cancel');
      expect(find.text('Pay rent'), findsOneWidget);
      await app.tapText('Delete');
      await app.tap(find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text('No overdue or deferred tasks'), findsOneWidget);
      await app.tapText('Next Step');

      // Step 3: the report, with the area that got no time.
      expect(find.text('Weekly Progress Report'), findsOneWidget);
      expect(
        find.bySemanticsLabel('English: 0 min, Health: 1 h 30 min'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Completed tasks worked on: 1'),
        findsOneWidget,
      );
      await app.tapText('Back');
      expect(find.text('Step 2 of 4'), findsOneWidget);
      await app.tapText('Back');
      expect(find.text('Step 1 of 4'), findsOneWidget);
      await app.tapText('Next Step');
      await app.tapText('Next Step');
      expect(find.text('Step 3 of 4'), findsOneWidget);
      await app.tapText('Next Step');

      // Step 4: the Mission Statement.
      expect(find.text('Step 4 of 4'), findsOneWidget);
      expect(find.textContaining('Version 1 · '), findsOneWidget);
      await app.tapText('Edit Mission Statement');
      await app.enter('Mission Statement', 'Live better');
      await app.tapText('Save new version');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Live better'), findsOneWidget);
      expect(find.textContaining('Version 2 · '), findsOneWidget);
      await app.tapText('Finish Review');

      expect(find.text('Start Weekly Review'), findsOneWidget);
      expect(find.textContaining('Last review: '), findsOneWidget);
      expect(await app.review.isReviewReminderDue(), isFalse);
      semantics.dispose();
    });
  }

  testWidgets('a review in progress survives visiting another view', (
    tester,
  ) async {
    final app = await AppHarness.start(tester, prepare: prepare);
    await app.goTo('Weekly Review');
    await app.tapText('Start Weekly Review');
    await app.tapText('Next Step');

    await app.goTo('Reports');
    await app.goTo('Weekly Review');

    expect(find.text('Step 2 of 4'), findsOneWidget);
  });

  testWidgets('works without any data', (tester) async {
    final app = await AppHarness.start(tester, window: phoneWindow);
    await app.goTo('Weekly Review');
    await app.tapText('Start Weekly Review');
    expect(find.text('Inbox is empty'), findsOneWidget);
    await app.tapText('Next Step');
    expect(find.text('No overdue or deferred tasks'), findsOneWidget);
    await app.tapText('Next Step');
    expect(find.textContaining('No Focus Areas yet.'), findsOneWidget);
    await app.tapText('Next Step');
    expect(find.text('Create Mission Statement'), findsOneWidget);
    await app.tapText('Finish Review');
    expect(find.textContaining('Last review: '), findsOneWidget);
  });

  for (final window in [wideWindow, const Size(320, 640)]) {
    testWidgets('edits the schedule in a window of $window', (tester) async {
      final app = await AppHarness.start(tester, window: window);
      await app.goTo('Weekly Review');

      await app.tapText('Edit schedule');
      await app.choose('Day', 'Friday');
      await app.tapText('Time: 19:00');
      await app.tap(find.byTooltip('Switch to text input mode'));
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), '8');
      await tester.enterText(fields.at(1), '05');
      await app.tapText('OK');
      await app.tap(find.byType(Switch));
      await app.tapText('Save Schedule');

      expect(
        find.textContaining(
          RegExp(r'^Every Friday at (08|20):05 · Reminder Off$'),
        ),
        findsOneWidget,
      );
      final schedule = await app.review.getReviewSchedule();
      expect(schedule.day, DayOfWeek.friday);
      expect(schedule.reminderEnabled, isFalse);
      await app.goTo('Dashboard');
      expect(find.text('Start review'), findsNothing);
    });
  }
}
