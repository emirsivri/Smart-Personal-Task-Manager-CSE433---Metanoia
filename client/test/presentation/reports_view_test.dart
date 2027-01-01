import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/reports/focus_area_time_chart.dart';
import 'package:sptm_client/presentation/reports/time_trend_chart.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> prepare(AppServices services) async {
    final missions = services.missionManager;
    await missions.saveMissionStatement('Live well');
    final health = await missions.addFocusArea('Health');
    await missions.addFocusArea('English');
    final run = await createTask(
      services,
      'Run',
      focusAreaId: health.id,
      status: TaskStatus.completed,
    );
    await createTask(services, 'Swim', focusAreaId: health.id);
    final plan = await createTask(services, 'Plan');
    final today = DateTime.now();
    for (final (task, daysAgo, minutes) in [
      (run, 0, 30),
      (run, 3, 60),
      (plan, 20, 45),
    ]) {
      await services.progressService.addTimeSpentEntry(
        task.id,
        DateTime(today.year, today.month, today.day - daysAgo),
        Duration(minutes: minutes),
      );
    }
    await services.taskManager.archiveTask(run.id);
  }

  for (final window in [
    wideWindow,
    phoneWindow,
    const Size(320, 640),
    const Size(840, 700),
  ]) {
    testWidgets('UC-6: reports on every period in a window of $window', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await AppHarness.start(
        tester,
        window: window,
        prepare: prepare,
      );
      await app.goTo('Reports');

      // The week is shown first, including the area without any time.
      expect(find.bySemanticsLabel('Time spent: 1 h 30 min'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Completed tasks worked on: 1'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('English: 0 min, Health: 1 h 30 min'),
        findsOneWidget,
      );
      BarChart trend() => tester.widget<BarChart>(
        find.descendant(
          of: find.byType(TimeTrendChart),
          matching: find.byType(BarChart),
        ),
      );
      expect(trend().data.barGroups, hasLength(7));
      // Archived completed tasks count (FR-7).
      expect(
        find.bySemanticsLabel(
          'Health: 50%, 1 of 2 tasks completed, 1 h 30 min spent',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Overall mission: 33%, 1 of 3 tasks completed, 2 h 15 min spent',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('English: 0%, No tasks yet, 0 min spent'),
        findsOneWidget,
      );

      await app.tapText('Month');
      expect(trend().data.barGroups, hasLength(30));
      expect(
        find.bySemanticsLabel(
          'English: 0 min, Health: 1 h 30 min, Mission Statement: 45 min',
        ),
        findsOneWidget,
      );

      await app.tapText('Day');
      expect(find.bySemanticsLabel('Time spent: 30 min'), findsOneWidget);
      expect(find.byType(FocusAreaTimeChart), findsOneWidget);
      expect(find.byType(TimeTrendChart), findsNothing);
      semantics.dispose();
    });
  }

  testWidgets('follows changes and keeps the time of removed areas', (
    tester,
  ) async {
    final app = await AppHarness.start(tester, prepare: prepare);
    await app.goTo('Reports');

    final swim = (await app.tasks.findTasks()).firstWhere(
      (task) => task.title == 'Swim',
    );
    await app.progress.addTimeSpentEntry(
      swim.id,
      DateTime.now(),
      const Duration(minutes: 30),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 h'), findsAtLeast(1));

    await app.tasks.changeStatus(swim.id, TaskStatus.inProgress);
    await app.tasks.changeStatus(swim.id, TaskStatus.completed);
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 tasks completed'), findsOneWidget);

    await app.missions.removeFocusArea(swim.focusAreaId!);
    await app.goTo('Dashboard');
    await app.goTo('Reports');
    expect(find.text('Removed Focus Areas'), findsOneWidget);
    expect(find.text('Health'), findsNothing);
  });

  testWidgets('explains what to do without any data', (tester) async {
    final app = await AppHarness.start(tester, window: phoneWindow);
    await app.goTo('Reports');

    expect(find.textContaining('No Focus Areas yet.'), findsOneWidget);
    expect(
      find.textContaining('No time logged in this period.'),
      findsOneWidget,
    );
    expect(find.byType(BarChart), findsNothing);
    expect(find.text('No tasks yet'), findsOneWidget);
  });
}
