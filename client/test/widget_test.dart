import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import 'support/app_harness.dart';

void main() {
  testWidgets('starts on the Dashboard once the services are open', (
    tester,
  ) async {
    final opening = Completer<AppServices>();
    await tester.pumpWidget(SptmApp(openServices: () => opening.future));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Smart Personal Task Manager');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    opening.complete(AppServices.forDatabase(LocalDatabase.inMemory()));
    await tester.pumpAndSettle();

    expect(find.text('Create your Mission Statement'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('explains an unreadable database and can try again', (
    tester,
  ) async {
    var isReadable = false;
    await tester.pumpWidget(
      SptmApp(
        openServices: () async => isReadable
            ? AppServices.forDatabase(LocalDatabase.inMemory())
            : throw const LocalDatabaseUnavailableException('Wrong key.'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your data could not be opened'), findsOneWidget);
    expect(
      find.text('Wrong key. Your data has not been changed.'),
      findsOneWidget,
    );

    isReadable = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Create your Mission Statement'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reports any other startup failure', (tester) async {
    await tester.pumpWidget(
      SptmApp(openServices: () async => throw StateError('broken')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isStateError);
    expect(find.text('The app could not be started.'), findsOneWidget);
  });

  for (final (window, hasSidebar) in [
    (wideWindow, true),
    (const Size(840, 700), true),
    // A phone in landscape: the sidebar has to scroll.
    (const Size(844, 390), true),
    (const Size(839, 700), false),
    (phoneWindow, false),
  ]) {
    final navigation = hasSidebar ? 'sidebar' : 'drawer';
    testWidgets('a window of $window navigates with a $navigation', (
      tester,
    ) async {
      final app = await AppHarness.start(
        tester,
        window: window,
        prepare: (services) async {
          await services.missionManager.saveMissionStatement('Live well');
          final area = await services.missionManager.addFocusArea('Health');
          await createTask(services, 'Run', focusAreaId: area.id);
        },
      );
      expect(
        find.byType(NavigationRail),
        hasSidebar ? findsOneWidget : findsNothing,
      );
      expect(
        find.byTooltip('Open navigation menu'),
        hasSidebar ? findsNothing : findsOneWidget,
      );

      await app.goTo('Inbox');
      expect(find.text('Your Inbox is empty.'), findsOneWidget);
      await app.goTo('Task List');
      expect(find.text('Search tasks'), findsOneWidget);
      await app.goTo('Covey View');
      expect(find.text('Q1: Urgent and Important'), findsOneWidget);
      await app.goTo('Reports');
      expect(find.text('Overall mission'), findsOneWidget);
      await app.goTo('Weekly Review');
      expect(find.text('Start Weekly Review'), findsOneWidget);
      await app.goTo('Mission Statement');
      expect(find.text('Version history'), findsOneWidget);
      await app.goTo('Dashboard');
      expect(find.text('Task Summary'), findsOneWidget);
      await app.newTask();
      expect(find.text('Save Task'), findsOneWidget);
    });
  }

  testWidgets('the drawer of a narrow phone shows every label on one line', (
    tester,
  ) async {
    await AppHarness.start(
      tester,
      window: const Size(320, 640),
      prepare: (services) => services.gtdService.captureInboxItem('Call Sam'),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    for (final label in [
      'Dashboard',
      'Inbox (1)',
      'Task List',
      'Covey View',
      'Reports',
      'Weekly Review',
      'Mission Statement',
    ]) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(NavigationDrawer),
          matching: find.text(label),
        ),
      );
      final lines = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: label.length),
      );
      expect({for (final line in lines) line.top}, hasLength(1), reason: label);
    }
  });
}
