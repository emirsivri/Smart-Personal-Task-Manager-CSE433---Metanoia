import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/covey/covey.dart';
import 'package:sptm_client/presentation/tasks/tasks.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> writeMission(AppServices services) =>
      services.missionManager.saveMissionStatement('Live well');

  group('TaskFormView', () {
    testWidgets('UC-2, UC-3: a task is created and its suggestion accepted', (
      tester,
    ) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          await services.missionManager.addFocusArea('Health');
        },
      );

      await app.tapText('New Task');
      expect(find.text('Live well'), findsOneWidget);
      await app.tapText('Save Task');
      // UC-2 5a: everything that is missing is highlighted.
      expect(find.text('Enter a title.'), findsOneWidget);
      expect(
        find.text('Choose the Mission Statement or a Focus Area.'),
        findsOneWidget,
      );
      expect(await app.tasks.findTasks(), isEmpty);

      await app.enter('Title', 'Run');
      await app.choose('Linked to', 'Focus Area: Health');
      await app.enter('Location', 'Park');
      await app.tapText('High');
      expect(find.text('Enter a title.'), findsNothing);
      await app.tapText('Save Task');

      expect(find.text('Q2: Not Urgent and Important'), findsOneWidget);
      expect(
        find.text('Not urgent: no due date. Important: high priority.'),
        findsOneWidget,
      );
      await app.tapText('Accept');
      expect(find.byType(TaskFormView), findsNothing);

      final task = (await app.tasks.findTasks()).single;
      expect(task.title, 'Run');
      expect(task.location, 'Park');
      expect(task.priority, Priority.high);
      expect(task.quadrant, CoveyQuadrant.q2);

      await app.goTo('Covey View');
      expect(
        find.descendant(
          of: find.byType(CoveyQuadrantView),
          matching: find.text('Run'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('UC-3 4b: a skipped suggestion leaves the task unclassified', (
      tester,
    ) async {
      final app = await AppHarness.start(tester, prepare: writeMission);
      await app.tapText('New Task');
      await app.enter('Title', 'Run');
      await app.choose('Linked to', 'Mission Statement');
      await app.tapText('Save Task');
      await app.tapText('Skip');

      await app.goTo('Task List');
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Unclassified'), findsOneWidget);
      await app.goTo('Covey View');
      expect(find.text('Run'), findsNothing);
      expect(
        find.textContaining('Unclassified tasks are not shown'),
        findsOneWidget,
      );
    });

    testWidgets('UC-3 4a: another quadrant can be chosen', (tester) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          await createTask(services, 'Run');
        },
      );
      await app.goTo('Task List');

      await app.tap(find.byTooltip('Task actions'));
      await app.tapText('Classify');
      await app.tapText('Choose Another');
      await app.tapText('Q4: Not Urgent and Not Important');

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Q4'), findsOneWidget);
    });

    testWidgets('editing keeps what the form does not show', (tester) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          final statement = await services.missionManager
              .getCurrentMissionStatement();
          await services.taskManager.createTask(
            TaskData(
              title: 'Prepare meeting',
              priority: Priority.medium,
              dueDate: DateTime(2031, 5, 4, 10, 30),
              missionStatementId: statement!.id,
              sourceAppointmentRef: 'appointment-1',
            ),
          );
        },
      );
      await app.goTo('Task List');
      await app.tapText('Prepare meeting');
      expect(find.text('Due 4 May 2031, 10:30'), findsAtLeast(1));

      await app.enter('Title', 'Prepare the meeting');
      await app.tapText('Save Task');

      // Neither due date nor priority changed, so nothing is suggested.
      expect(find.byType(AlertDialog), findsNothing);
      final task = (await app.tasks.findTasks()).single;
      expect(task.title, 'Prepare the meeting');
      expect(task.sourceAppointmentRef, 'appointment-1');
      expect(task.dueDate, DateTime(2031, 5, 4, 10, 30).toUtc());

      await app.tapText('Prepare the meeting');
      await app.tap(find.byTooltip('Clear due date'));
      await app.tapText('Low');
      await app.tapText('Save Task');
      expect(find.text('Suggested quadrant'), findsOneWidget);
      await app.tapText('Skip');
      expect((await app.tasks.findTasks()).single.dueDate, isNull);
    });

    testWidgets('a due date is picked for the end of the day', (tester) async {
      final app = await AppHarness.start(tester, prepare: writeMission);
      await app.tapText('New Task');
      await app.tapText('Set due date');
      await app.tapText('OK');

      final today = DateTime.now();
      expect(
        find.textContaining(RegExp('^Due ${today.day} .* 23:59')),
        findsOneWidget,
      );
      await app.tap(find.byTooltip('Clear due date'));
      expect(find.text('Set due date'), findsOneWidget);
    });

    testWidgets('subtasks and checklist are edited in place', (tester) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          await createTask(services, 'Write report');
        },
      );
      await app.goTo('Task List');
      await app.tapText('Write report');

      await app.tapText('Add Subtask');
      expect(find.text('Enter a text.'), findsOneWidget);
      await app.enter('New subtask', 'Outline');
      await app.tapText('Add Subtask');
      await app.tap(find.byType(DropdownButton<TaskStatus>));
      await tester.tap(find.text('Completed').last);
      await tester.pumpAndSettle();

      for (final text in ['Figures', 'Spelling']) {
        await app.enter('New checklist item', text);
        await app.tapText('Add Item');
      }
      expect(find.text('0% complete'), findsOneWidget);
      await app.tapText('Figures');
      expect(find.text('50% complete'), findsOneWidget);
      await app.tapText('Figures');
      expect(find.text('0% complete'), findsOneWidget);
      await app.tapText('Figures');

      final task = (await app.tasks.findTasks()).single;
      final subtask = (await app.tasks.getSubtasks(task.id)).single;
      expect(subtask.title, 'Outline');
      expect(subtask.status, TaskStatus.completed);
      final items = await app.tasks.getChecklistItems(task.id);
      expect([for (final item in items) item.done], [true, false]);
    });

    testWidgets('UC-6 3a: time is logged, corrected and deleted', (
      tester,
    ) async {
      final app = await AppHarness.start(
        tester,
        window: phoneWindow,
        prepare: (services) async {
          await writeMission(services);
          await createTask(services, 'Write report');
        },
      );
      await app.goTo('Task List');
      await app.tapText('Write report');
      expect(find.text('Total: 0 min'), findsOneWidget);

      await app.tapText('Log Time');
      await app.tapText('Save Time');
      expect(find.text('Enter at least one minute.'), findsOneWidget);
      await app.enter('Hours', '2');
      expect(find.text('Enter at least one minute.'), findsNothing);
      await app.enter('Minutes', '15');
      await app.tapText('Save Time');
      expect(find.text('Total: 2 h 15 min'), findsOneWidget);

      // The day can be changed for new entries.
      await app.tapText('Log Time');
      await app.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byIcon(Icons.event),
        ),
      );
      await app.tap(find.byTooltip('Previous month'));
      await app.tapText('1');
      await app.tapText('OK');
      await app.enter('Minutes', '45');
      await app.tapText('Save Time');
      expect(find.text('Total: 3 h'), findsOneWidget);
      final today = DateTime.now();
      final task = (await app.tasks.findTasks()).single;
      var entries = await app.progress.getTimeSpentEntries(task.id);
      expect(
        [for (final entry in entries) entry.date],
        [
          DateTime.utc(today.year, today.month, today.day),
          DateTime.utc(today.year, today.month - 1),
        ],
      );

      await app.tap(find.byIcon(Icons.edit_outlined).first);
      expect(find.widgetWithText(TextField, '15'), findsOneWidget);
      await app.enter('Hours', '1');
      await app.enter('Minutes', '0');
      await app.tapText('Save Time');
      expect(find.text('Total: 1 h 45 min'), findsOneWidget);

      await app.tap(find.byIcon(Icons.delete_outline).first);
      await app.tapText('Delete');
      expect(find.text('Total: 45 min'), findsOneWidget);
      entries = await app.progress.getTimeSpentEntries(task.id);
      expect(entries.single.duration, const Duration(minutes: 45));
    });

    testWidgets('the time of an archived task is read-only', (tester) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          final task = await createTask(
            services,
            'Run',
            status: TaskStatus.completed,
          );
          await services.progressService.addTimeSpentEntry(
            task.id,
            DateTime.now(),
            const Duration(minutes: 20),
          );
          await services.taskManager.archiveTask(task.id);
        },
      );
      await app.goTo('Task List');
      await app.tapText('Show Archived');
      await app.tapText('Run');

      expect(find.text('Total: 20 min'), findsOneWidget);
      expect(find.text('Log Time'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('a task needs a Mission Statement first', (tester) async {
      final app = await AppHarness.start(tester);
      await app.tapText('New Task');

      await app.tapText('Create your Mission Statement');

      expect(find.byType(TaskFormView), findsNothing);
      expect(find.text('Values'), findsOneWidget);
    });
  });

  testWidgets('UC-4 6a: Contexts and Next Action are edited in the form', (
    tester,
  ) async {
    final app = await AppHarness.start(
      tester,
      prepare: (services) async {
        await writeMission(services);
        final home = await services.gtdService.createContext('@home');
        await createTask(services, 'Run', contextIds: [home.id]);
      },
    );
    await app.goTo('Task List');
    expect(find.text('Next Action'), findsNothing);
    await app.tapText('Run');

    Finder chip(String name) => find.widgetWithText(FilterChip, name);
    expect(tester.widget<FilterChip>(chip('@home')).selected, isTrue);
    await app.tap(chip('@home'));
    await app.enter('New Context', '@HOME');
    await app.tapText('Add Context');
    expect(
      find.text('There already is a Context named "@home".'),
      findsOneWidget,
    );
    await app.enter('New Context', '@park');
    await app.tapText('Add Context');
    expect(tester.widget<FilterChip>(chip('@park')).selected, isTrue);
    await app.tapText('Next Action');
    await app.tapText('Save Task');

    expect(find.byType(TaskFormView), findsNothing);
    expect(find.text('Next Action'), findsOneWidget);
    final task = (await app.gtd.getNextActions()).single;
    expect(
      [for (final c in await app.gtd.getContextsForTask(task.id)) c.name],
      ['@park'],
    );

    await app.tapText('Run');
    await app.tapText('Next Action');
    await app.tapText('Save Task');
    expect(await app.gtd.getNextActions(), isEmpty);
  });

  testWidgets('a new task gets its Contexts and Next Action flag', (
    tester,
  ) async {
    final app = await AppHarness.start(
      tester,
      window: phoneWindow,
      prepare: (services) async {
        await writeMission(services);
        await services.gtdService.createContext('@home');
      },
    );
    await app.tapText('New Task');
    await app.enter('Title', 'Clean');
    await app.choose('Linked to', 'Mission Statement');
    await app.tapText('@home');
    await app.tapText('Next Action');
    await app.tapText('Save Task');
    await app.tapText('Skip');

    final home = (await app.gtd.getContexts()).single;
    expect((await app.gtd.getNextActions(home.id)).single.title, 'Clean');
  });

  group('TaskListView', () {
    testWidgets('changes the status and archives completed tasks', (
      tester,
    ) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          await createTask(services, 'Run');
        },
      );
      await app.goTo('Task List');
      expect(find.text('Live well'), findsOneWidget);

      await app.tap(find.byTooltip('Change status'));
      // Only what RAD Figure 3 allows is offered.
      expect(find.text('Change to Completed'), findsNothing);
      expect(find.text('Change to Deferred'), findsOneWidget);
      await app.tapText('Change to In Progress');
      await app.tap(find.byTooltip('Task actions'));
      expect(find.text('Archive'), findsNothing);
      await app.tapText('Classify');
      await app.tapText('Skip');
      await app.tap(find.byTooltip('Change status'));
      await app.tapText('Change to Completed');

      await app.tap(find.byTooltip('Task actions'));
      await app.tapText('Archive');
      await app.tapText('Archive');
      expect(find.text('Run'), findsNothing);

      await app.tapText('Show Archived');
      expect(find.text('Archived'), findsOneWidget);
      await app.tapText('Run');
      expect(find.text('This task is archived and read-only.'), findsOneWidget);
      expect(find.text('Save Task'), findsNothing);
      expect(find.text('Add Subtask'), findsNothing);
      final title = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Title'),
      );
      expect(title.enabled, isFalse);
    });

    testWidgets('UC-2 1b: deleting needs a confirmation', (tester) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          await createTask(services, 'Run');
        },
      );
      await app.goTo('Task List');

      await app.tap(find.byTooltip('Task actions'));
      await app.tapText('Delete');
      await app.tapText('Cancel');
      expect(find.text('Run'), findsOneWidget);

      await app.tap(find.byTooltip('Task actions'));
      await app.tapText('Delete');
      await app.tapText('Delete');
      expect(find.text('Run'), findsNothing);
      expect(find.text('No tasks to show.'), findsOneWidget);
    });

    testWidgets('explains why a task cannot be reopened, and how to fix it', (
      tester,
    ) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          final area = await services.missionManager.addFocusArea('Health');
          await createTask(
            services,
            'Run',
            focusAreaId: area.id,
            status: TaskStatus.completed,
          );
          await services.missionManager.removeFocusArea(area.id);
        },
      );
      await app.goTo('Task List');
      expect(find.text('Removed Focus Area'), findsOneWidget);

      await app.tap(find.byTooltip('Change status'));
      await app.tapText('Change to In Progress');
      expect(
        find.textContaining('The Focus Area of this task has been removed.'),
        findsOneWidget,
      );
      await app.tapText('OK');

      await app.tapText('Run');
      await app.choose('Linked to', 'Mission Statement');
      await app.tapText('Save Task');
      await app.tap(find.byTooltip('Change status'));
      await app.tapText('Change to In Progress');
      expect(
        (await app.tasks.findTasks()).single.status,
        TaskStatus.inProgress,
      );
    });

    testWidgets('filters and searches', (tester) async {
      final app = await AppHarness.start(
        tester,
        prepare: (services) async {
          await writeMission(services);
          final area = await services.missionManager.addFocusArea('Health');
          final home = await services.gtdService.createContext('@home');
          await createTask(
            services,
            'Run',
            focusAreaId: area.id,
            contextIds: [home.id],
          );
          await createTask(services, 'Read', status: TaskStatus.deferred);
          await createTask(services, 'Pay', dueDate: DateTime(2001));
        },
      );
      await app.goTo('Task List');

      void expectShown(Set<String> titles) {
        for (final title in ['Run', 'Read', 'Pay']) {
          expect(
            find.text(title),
            titles.contains(title) ? findsOneWidget : findsNothing,
            reason: title,
          );
        }
      }

      expectShown({'Run', 'Read', 'Pay'});
      await app.enter('Search tasks', 'r');
      expectShown({'Run', 'Read'});
      await app.enter('Search tasks', '');

      await app.choose('Focus Area', 'Health');
      expectShown({'Run'});
      await app.choose('Focus Area', 'All');
      await app.choose('Context', '@home');
      expectShown({'Run'});
      expect(find.widgetWithText(LabelBadge, '@home'), findsOneWidget);
      await app.choose('Context', 'All');
      await app.choose('Status', 'Deferred');
      expectShown({'Read'});
      await app.choose('Status', 'All');

      await app.tapText('Due before…');
      await app.tapText('OK');
      expectShown({'Pay'});
      await app.tap(find.byTooltip('Clear due date filter'));
      expectShown({'Run', 'Read', 'Pay'});
    });
  });
}
