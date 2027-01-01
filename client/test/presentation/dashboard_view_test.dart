import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart'
    show LocalDatabase;
import 'package:sptm_client/presentation/tasks/tasks.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

import '../support/app_harness.dart';
import '../support/fake_sync_server.dart';
import '../support/records.dart' as records;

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

  testWidgets('UC-4: shows the Next Actions of a Context', (tester) async {
    final app = await AppHarness.start(
      tester,
      prepare: (services) async {
        await prepare(services);
        final home = await services.gtdService.createContext('@home');
        final work = await services.gtdService.createContext('@work');
        for (final (title, context) in [('Clean', home), ('Mail', work)]) {
          await createTask(
            services,
            title,
            nextAction: true,
            contextIds: [context.id],
            dueDate: DateTime(2031, 5, 4, 10, 30),
          );
        }
        await createTask(
          services,
          'Later',
          nextAction: true,
          status: TaskStatus.deferred,
        );
      },
    );
    final tiles = find.byType(ListTile);
    Finder inTile(String text) =>
        find.descendant(of: tiles, matching: find.text(text));

    expect(tiles, findsNWidgets(2));
    expect(inTile('@home'), findsOneWidget);
    expect(inTile('@work'), findsOneWidget);
    expect(inTile('Due 4 May 2031, 10:30'), findsNWidgets(2));

    await app.choose('Context', '@work');
    expect(tiles, findsOneWidget);
    expect(inTile('Mail'), findsOneWidget);

    // The card follows changes made elsewhere.
    final mail = (await app.gtd.getNextActions()).firstWhere(
      (task) => task.title == 'Mail',
    );
    await app.gtd.removeContext(
      mail.id,
      (await app.gtd.getContextsForTask(mail.id)).single.id,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No next actions.'), findsOneWidget);

    await app.choose('Context', 'All');
    await app.tapText('Mail');
    expect(find.byType(TaskFormView), findsOneWidget);
  });

  for (final window in [wideWindow, phoneWindow]) {
    testWidgets('UC-7: reminds of the Weekly Review until it is finished in a '
        'window of $window', (tester) async {
      final app = await AppHarness.start(
        tester,
        window: window,
        prepare: (services) async {
          await prepare(services);
          await services.gtdService.captureInboxItem('Call Sam');
        },
      );
      const reminder = 'Weekly Review due Sunday 19:00 · ';
      expect(find.text('${reminder}1 unprocessed Inbox item'), findsOneWidget);
      await app.gtd.captureInboxItem('Buy milk');
      await tester.pumpAndSettle();
      expect(find.text('${reminder}2 unprocessed Inbox items'), findsOneWidget);

      // UC-7 1a: postponing keeps the reminder.
      await app.tapText('Start review');
      expect(find.text('Step 1 of 4'), findsOneWidget);
      await app.tapText('Postpone');
      expect(find.text('Start Weekly Review'), findsOneWidget);
      await app.goTo('Dashboard');
      expect(find.textContaining(reminder), findsOneWidget);

      await app.tapText('Start review');
      for (var i = 0; i < 3; i++) {
        await app.tapText('Next Step');
      }
      await app.tapText('Finish Review');
      await app.goTo('Dashboard');
      expect(find.textContaining(reminder), findsNothing);
    });

    testWidgets('a disabled reminder is not shown in a window of $window', (
      tester,
    ) async {
      await AppHarness.start(
        tester,
        window: window,
        prepare: (services) => services.weeklyReviewService.setReviewSchedule(
          DayOfWeek.sunday,
          19,
          0,
          false,
        ),
      );
      expect(find.text('Start review'), findsNothing);
    });

    testWidgets('starts below the top bar in a window of $window', (
      tester,
    ) async {
      await AppHarness.start(tester, window: window, prepare: prepare);

      final appBar = tester.getRect(find.byType(AppBar));
      final banner = tester.getRect(find.byType(MissionBanner));
      expect(banner.top, appBar.bottom + 24);
    });
  }

  group('sync status', () {
    late FakeSyncServer server;

    Future<AppHarness> startSignedIn(WidgetTester tester) async {
      server = FakeSyncServer();
      final database = LocalDatabase.inMemory();
      await records.insertUser(database);
      return AppHarness.start(
        tester,
        services: await AppServices.forDatabase(
          database,
          keyStore: await signedInKeyStore(server),
          httpClient: server.client,
        ),
      );
    }

    testWidgets('a restored session opens the Dashboard and synchronizes', (
      tester,
    ) async {
      final app = await startSignedIn(tester);
      expect(find.textContaining('Synced '), findsOneWidget);

      // Another device adds a task.
      await app.missions.saveMissionStatement('Live well');
      await app.tapText('Sync now');
      server.put(
        'task',
        't9',
        records.task('t9', title: 'From my phone').toJson()
          ..['next_action'] = true,
        updatedAt: DateTime.now(),
      );
      await app.tapText('Sync now');

      expect(find.text('From my phone'), findsOneWidget);
    });

    testWidgets('shows a running synchronization', (tester) async {
      final app = await startSignedIn(tester);
      final answer = Completer<http.Response?>();
      server.intercept = (_) => answer.future;

      await tester.tap(find.text('Sync now'));
      await tester.pump();

      expect(find.text('Syncing...'), findsOneWidget);
      final button = find.ancestor(
        of: find.text('Sync now'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      );
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      answer.complete(null);
      await tester.pumpAndSettle();
      expect(find.text('Syncing...'), findsNothing);
      expect(app.services.authService.isAuthenticated(), isTrue);
    });

    testWidgets('shows unsent changes while offline, and errors', (
      tester,
    ) async {
      final app = await startSignedIn(tester);
      server.intercept = (_) => throw const SocketException('offline');
      await app.gtd.captureInboxItem('Call Sam');
      await app.tapText('Sync now');
      expect(find.text('Offline (1 pending)'), findsOneWidget);

      server.intercept = (_) => http.Response('', 500);
      await app.tapText('Sync now');
      expect(find.text('Sync failed (1 pending)'), findsOneWidget);
      expect(find.textContaining('server has a problem'), findsOneWidget);
    });

    testWidgets('tells which changes were replaced', (tester) async {
      final app = await startSignedIn(tester);
      final item = await app.gtd.captureInboxItem('Call Sam');
      await app.tapText('Sync now');
      await app.gtd.deleteInboxItem(item.id);
      server.put(
        'inbox_item',
        item.id,
        records.inboxItem(item.id).toJson()..['text'] = 'Call Sam today',
        updatedAt: DateTime.now().add(const Duration(minutes: 1)),
      );

      await app.tapText('Sync now');
      expect(find.textContaining('1 change was replaced'), findsOneWidget);
      await app.tapText('Show details');
      expect(find.text('Call Sam'), findsOneWidget);
      await app.tapText('Close');
      await app.tapText('Dismiss');

      expect(find.textContaining('was replaced'), findsNothing);
    });
  });
}
