import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('UC-1: a new user writes, edits and looks back at the Mission '
      'Statement', (tester) async {
    final app = await AppHarness.start(tester);

    await app.tapText('Create your Mission Statement');
    for (final topic in ['Values', 'Goals', 'Long-term aspirations']) {
      expect(find.text(topic), findsOneWidget);
    }
    expect(find.text('Version history'), findsNothing);

    await app.enter('Mission Statement', 'Live well');
    await app.tapText('Save Mission Statement');
    expect(find.text('Values'), findsNothing);
    expect(find.text('Version 1 (current)'), findsOneWidget);

    await app.enter('Mission Statement', 'Live well and help others');
    await app.tapText('Save new version');
    expect(find.text('Version 2 (current)'), findsOneWidget);

    await app.tapText('Version 1');
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Live well')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      findsNothing,
    );
    await app.tapText('Close');

    await app.goTo('Dashboard');
    expect(find.text('Live well and help others'), findsOneWidget);
    expect(find.textContaining('Version 2 · updated'), findsOneWidget);
  });

  testWidgets('UC-1 3a: an empty Mission Statement is rejected', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.goTo('Mission Statement');

    await app.enter('Mission Statement', '   ');
    await app.tapText('Save Mission Statement');

    const error = 'The Mission Statement must not be empty.';
    expect(find.text(error), findsOneWidget);
    expect(await app.missions.getCurrentMissionStatement(), isNull);

    await app.enter('Mission Statement', 'Live well');
    expect(find.text(error), findsNothing);
  });

  testWidgets('Focus Areas can be added, renamed and removed', (tester) async {
    final app = await AppHarness.start(
      tester,
      prepare: (services) =>
          services.missionManager.saveMissionStatement('Live well'),
    );
    await app.goTo('Mission Statement');

    await app.tapText('Add Focus Area');
    await app.tapText('Save');
    expect(
      find.text('The name of a Focus Area must not be empty.'),
      findsOneWidget,
    );
    await app.enter('Name', 'Health');
    await app.enter('Description (optional)', 'Stay fit');
    await app.tapText('Save');
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Stay fit'), findsOneWidget);

    await app.tap(find.byTooltip('Rename Health'));
    await app.enter('Name', 'Fitness');
    await app.tapText('Save');
    expect(find.text('Fitness'), findsOneWidget);
    expect(find.text('Health'), findsNothing);

    await app.tap(find.byTooltip('Remove Fitness'));
    await app.tapText('Remove');
    expect(find.text('Fitness'), findsNothing);
    expect(await app.missions.getFocusAreas(), isEmpty);
  });

  testWidgets('UC-1 4a: a Focus Area with active tasks is kept', (
    tester,
  ) async {
    final app = await AppHarness.start(
      tester,
      prepare: (services) async {
        await services.missionManager.saveMissionStatement('Live well');
        final area = await services.missionManager.addFocusArea('Health');
        await createTask(services, 'Run', focusAreaId: area.id);
      },
    );
    await app.goTo('Mission Statement');

    await app.tap(find.byTooltip('Remove Health'));
    await app.tapText('Remove');

    expect(
      find.textContaining('Reassign or complete the active tasks'),
      findsOneWidget,
    );
    await app.tapText('OK');
    expect(find.text('Health'), findsOneWidget);
    expect(await app.missions.getFocusAreas(), hasLength(1));
  });
}
