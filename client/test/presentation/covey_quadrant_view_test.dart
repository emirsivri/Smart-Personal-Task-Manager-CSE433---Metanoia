import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/covey/quadrant_panel.dart';
import 'package:sptm_client/presentation/tasks/tasks.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> prepare(AppServices services) async {
    await services.missionManager.saveMissionStatement('Live well');
    final area = await services.missionManager.addFocusArea('Health');
    final task = await createTask(
      services,
      'Run',
      focusAreaId: area.id,
      quadrant: CoveyQuadrant.q2,
    );
    await services.taskManager.addChecklistItem(task.id, 'Shoes');
    await createTask(services, 'Read', quadrant: CoveyQuadrant.q4);
  }

  Finder panel(CoveyQuadrant quadrant) => find.byWidgetPredicate(
    (widget) => widget is QuadrantPanel && widget.quadrant == quadrant,
  );

  Finder taskIn(CoveyQuadrant quadrant, String title) =>
      find.descendant(of: panel(quadrant), matching: find.text(title));

  Future<CoveyQuadrant?> storedQuadrant(AppHarness app, String title) async =>
      (await app.tasks.findTasks())
          .firstWhere((task) => task.title == title)
          .quadrant;

  for (final (name, window) in [
    ('side panel', wideWindow),
    ('bottom sheet', phoneWindow),
  ]) {
    testWidgets('the $name shows, checks off and moves a task', (tester) async {
      final app = await AppHarness.start(
        tester,
        window: window,
        prepare: prepare,
      );
      await app.goTo('Covey View');
      expect(find.byType(BottomSheet), findsNothing);
      await app.tap(taskIn(CoveyQuadrant.q2, 'Run'));
      expect(
        find.byType(BottomSheet),
        window == phoneWindow ? findsOneWidget : findsNothing,
      );
      expect(find.text('TASK DETAILS'), findsOneWidget);
      expect(find.text('0% complete'), findsOneWidget);

      expect(find.text('0 min'), findsOneWidget);
      final task = (await app.tasks.findTasks()).firstWhere(
        (task) => task.title == 'Run',
      );
      await app.progress.addTimeSpentEntry(
        task.id,
        DateTime.now(),
        const Duration(hours: 2, minutes: 15),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 h 15 min'), findsOneWidget);

      await app.tapText('Shoes');
      expect(find.text('100% complete'), findsOneWidget);

      await app.tapText('Move to quadrant');
      await tester.tap(find.text('Q1: Urgent and Important').last);
      await tester.pumpAndSettle();
      expect(taskIn(CoveyQuadrant.q1, 'Run'), findsOneWidget);
      expect(taskIn(CoveyQuadrant.q2, 'Run'), findsNothing);
      expect(await storedQuadrant(app, 'Run'), CoveyQuadrant.q1);

      await app.tapText('Open Task Details');
      expect(find.byType(TaskFormView), findsOneWidget);
    });
  }

  testWidgets(
    'a task is moved by dragging it',
    (tester) async {
      final app = await AppHarness.start(tester, prepare: prepare);
      await app.goTo('Covey View');

      final gesture = await tester.startGesture(
        tester.getCenter(taskIn(CoveyQuadrant.q2, 'Run')),
      );
      // Touch needs a long press first.
      await tester.pump(const Duration(seconds: 1));
      await gesture.moveBy(const Offset(0, 30));
      await gesture.moveTo(tester.getCenter(panel(CoveyQuadrant.q3)));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(taskIn(CoveyQuadrant.q3, 'Run'), findsOneWidget);
      expect(await storedQuadrant(app, 'Run'), CoveyQuadrant.q3);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );

  testWidgets('filters by Context', (tester) async {
    final app = await AppHarness.start(
      tester,
      prepare: (services) async {
        await prepare(services);
        final home = await services.gtdService.createContext('@home');
        await createTask(
          services,
          'Clean',
          quadrant: CoveyQuadrant.q3,
          contextIds: [home.id],
        );
      },
    );
    await app.goTo('Covey View');

    await app.choose('Context', '@home');
    expect(find.text('Clean'), findsOneWidget);
    expect(find.text('Run'), findsNothing);
    expect(find.text('Read'), findsNothing);

    await app.choose('Context', 'All');
    expect(find.text('Run'), findsOneWidget);
  });

  testWidgets('filters by Focus Area and labels the quadrants', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await AppHarness.start(tester, prepare: prepare);
    await app.goTo('Covey View');
    expect(
      find.bySemanticsLabel('Q4: Not Urgent and Not Important, 1 task'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Task Run, Health'), findsOneWidget);

    await app.choose('Focus Area', 'Health');

    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Read'), findsNothing);
    await app.tapText('Open Task List');
    expect(find.byType(TaskListView), findsOneWidget);
    semantics.dispose();
  });
}
