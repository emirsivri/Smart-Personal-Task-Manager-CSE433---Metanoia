import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> prepare(AppServices services) async {
    await services.missionManager.saveMissionStatement('Live well');
    final area = await services.missionManager.addFocusArea('Health');
    await createTask(services, 'Run', focusAreaId: area.id);
    await createTask(
      services,
      'Swim',
      focusAreaId: area.id,
      status: TaskStatus.completed,
    );
    await createTask(services, 'Plan', status: TaskStatus.deferred);
    await createTask(services, 'Read', status: TaskStatus.inProgress);
    await createTask(services, 'Write', status: TaskStatus.inProgress);
  }

  testWidgets('summarizes Focus Areas and tasks for everyone', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await AppHarness.start(tester, prepare: prepare);

    // Screen readers get complete labels.
    for (final label in [
      'Not Started: 1',
      'In Progress: 2',
      'Completed: 1',
      'Deferred: 1',
      'Focus Area Health, 1 active task',
      'Mission Statement',
    ]) {
      expect(find.bySemanticsLabel(label), findsAtLeast(1), reason: label);
    }

    final plan = (await app.tasks.findTasks()).firstWhere(
      (task) => task.title == 'Plan',
    );
    await app.tasks.changeStatus(plan.id, TaskStatus.inProgress);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('In Progress: 3'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('opens the tasks of a Focus Area', (tester) async {
    final app = await AppHarness.start(tester, prepare: prepare);

    await app.tapText('Health');

    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Swim'), findsOneWidget);
    expect(find.text('Plan'), findsNothing);
  });

  for (final window in [wideWindow, phoneWindow]) {
    testWidgets('starts below the top bar in a window of $window', (
      tester,
    ) async {
      await AppHarness.start(tester, window: window, prepare: prepare);

      final appBar = tester.getRect(find.byType(AppBar));
      final banner = tester.getRect(find.byType(MissionBanner));
      expect(banner.top, appBar.bottom + 24);
    });
  }
}
