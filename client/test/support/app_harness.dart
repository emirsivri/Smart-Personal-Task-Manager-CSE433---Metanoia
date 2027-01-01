import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

const wideWindow = Size(1280, 900);
const phoneWindow = Size(400, 850);

/// The whole app on top of an in-memory database.
class AppHarness {
  AppHarness._(this.tester, this.services);

  /// Starts the app. [prepare] can create data beforehand.
  static Future<AppHarness> start(
    WidgetTester tester, {
    Size window = wideWindow,
    Future<void> Function(AppServices services)? prepare,
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final services = await AppServices.forDatabase(LocalDatabase.inMemory());
    addTearDown(services.dispose);
    await prepare?.call(services);
    await tester.pumpWidget(SptmApp(services: services));
    await tester.pumpAndSettle();
    return AppHarness._(tester, services);
  }

  final WidgetTester tester;
  final AppServices services;

  MissionManager get missions => services.missionManager;
  TaskManager get tasks => services.taskManager;
  GTDService get gtd => services.gtdService;
  ProgressService get progress => services.progressService;
  WeeklyReviewService get review => services.weeklyReviewService;
  PrioritizationService get prioritization => services.prioritizationService;

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> enter(String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  /// Opens one of the main views. Their labels may end in a count.
  Future<void> goTo(String destination) async {
    final isWide = find.byType(NavigationRail).evaluate().isNotEmpty;
    if (!isWide) {
      await tap(find.byTooltip('Open navigation menu'));
    }
    await tap(
      find.descendant(
        of: find.byType(isWide ? NavigationRail : NavigationDrawer),
        matching: find.textContaining(destination),
      ),
    );
  }

  /// The number of InboxItems as shown next to the navigation.
  Finder inboxCount(int count) =>
      find.byType(NavigationRail).evaluate().isNotEmpty
      ? find.text('Inbox ($count)')
      : find.widgetWithText(Badge, '$count');

  /// Opens the form for a new task.
  Future<void> newTask() => tap(
    find.descendant(
      of: find.byType(AppBar),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text && widget.data == 'New Task' ||
            widget is Tooltip && widget.message == 'New Task',
      ),
    ),
  );

  /// Chooses [option] in the dropdown labelled [label].
  Future<void> choose(String label, String option) async {
    await tap(
      find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (widget) => widget is DropdownButtonFormField,
        ),
      ),
    );
    // The open menu comes after the button, which may show the same text.
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }
}

/// Creates a task that is linked to the Mission Statement or [focusAreaId].
Future<Task> createTask(
  AppServices services,
  String title, {
  Priority priority = Priority.medium,
  DateTime? dueDate,
  String? focusAreaId,
  CoveyQuadrant? quadrant,
  TaskStatus status = TaskStatus.notStarted,
  bool nextAction = false,
  List<String> contextIds = const [],
}) async {
  final statement = await services.missionManager.getCurrentMissionStatement();
  final manager = services.taskManager;
  var task = await manager.createTask(
    TaskData(
      title: title,
      priority: priority,
      dueDate: dueDate,
      missionStatementId: focusAreaId == null ? statement!.id : null,
      focusAreaId: focusAreaId,
    ),
  );
  if (quadrant != null) {
    task = await manager.setQuadrant(task.id, quadrant);
  }
  if (nextAction) {
    task = await manager.setNextAction(task.id, true);
  }
  for (final id in contextIds) {
    await services.gtdService.assignContext(task.id, id);
  }
  if (status == TaskStatus.completed) {
    task = await manager.changeStatus(task.id, TaskStatus.inProgress);
  }
  return status == task.status ? task : manager.changeStatus(task.id, status);
}
