import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/tasks/tasks.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> writeMission(AppServices services) =>
      services.missionManager.saveMissionStatement('Live well');

  for (final (name, window) in [
    ('wide', wideWindow),
    ('narrow', phoneWindow),
  ]) {
    testWidgets('UC-4: items are captured and processed in a $name window', (
      tester,
    ) async {
      final app = await AppHarness.start(
        tester,
        window: window,
        prepare: writeMission,
      );
      await app.goTo('Inbox');
      expect(find.text('Your Inbox is empty.'), findsOneWidget);

      await app.tapText('Add to Inbox');
      expect(find.text('An Inbox item must not be empty.'), findsOneWidget);
      await app.enter('What is on your mind?', 'Old idea');
      await app.tapText('Add to Inbox');
      await app.enter('What is on your mind?', 'Call the bank');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Inbox (2)'), findsOneWidget);

      // 5a: the oldest item requires no action.
      await app.tap(find.text('Delete').first);
      await app.tapText('Cancel');
      expect(find.text('Old idea'), findsOneWidget);
      await app.tap(find.text('Delete').first);
      await app.tap(find.text('Delete').last);
      expect(find.text('Old idea'), findsNothing);
      expect(find.text('Inbox (1)'), findsOneWidget);

      // 6a: Contexts are created along the way.
      await app.tapText('@phone');
      await app.enter('New Context', '@PHONE');
      await app.tapText('Add Context');
      expect(
        find.text('There already is a Context named "@phone".'),
        findsOneWidget,
      );
      await app.enter('New Context', '@bank');
      await app.tapText('Add Context');
      expect(find.widgetWithText(Chip, '@bank'), findsOneWidget);

      await app.tapText('Convert to Task');
      expect(find.text('New Task from Inbox'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Call the bank'), findsOneWidget);
      await app.tapText('Save Task');
      expect(
        find.text('Choose the Mission Statement or a Focus Area.'),
        findsOneWidget,
      );
      expect(await app.gtd.getUnprocessedItems(), hasLength(1));

      await app.choose('Linked to', 'Mission Statement');
      await app.tapText('@phone');
      await app.tapText('Next Action');
      await app.tapText('Save Task');
      expect(find.text('Suggested quadrant'), findsOneWidget);
      await app.tapText('Accept');

      expect(find.byType(TaskFormView), findsNothing);
      expect(find.text('Your Inbox is empty.'), findsOneWidget);
      expect(find.text('Inbox (1)'), findsNothing);
      final task = (await app.gtd.getNextActions()).single;
      expect(task.title, 'Call the bank');
      expect(task.quadrant, CoveyQuadrant.q2);
      final contexts = await app.gtd.getContextsForTask(task.id);
      expect(contexts.single.name, '@phone');

      await app.goTo('Dashboard');
      await app.choose('Context', '@bank');
      expect(find.text('Call the bank'), findsNothing);
      await app.choose('Context', '@phone');
      expect(find.text('Call the bank'), findsOneWidget);
    });

    testWidgets('+ Capture works from everywhere in a $name window', (
      tester,
    ) async {
      final app = await AppHarness.start(tester, window: window);
      final capture = window == wideWindow
          ? find.text('Capture')
          : find.byTooltip('Capture');

      await app.goTo('Covey View');
      await app.tap(capture);
      await app.tapText('Add to Inbox');
      expect(find.text('An Inbox item must not be empty.'), findsOneWidget);
      await app.enter('What is on your mind?', 'Buy milk');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Inbox (1)'), findsOneWidget);
      await app.goTo('Inbox');
      expect(find.text('Buy milk'), findsOneWidget);

      await app.tap(capture);
      await app.tapText('Cancel');
      expect(await app.gtd.getUnprocessedItems(), hasLength(1));
    });
  }
}
