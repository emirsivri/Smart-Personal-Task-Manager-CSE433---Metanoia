import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/task_management/task_management.dart'
    hide CoveyQuadrant;
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

/// Records every task it is notified about.
class RecordingListener implements TaskChangedListener {
  final received = <Task>[];

  @override
  void onTaskChanged(Task task) => received.add(task);
}

/// Considers long titles important and nothing urgent.
class TitleLengthClassifier implements CoveyClassifier {
  @override
  bool isUrgent(Task task) => false;

  @override
  bool isImportant(Task task) => task.title.length > 5;

  @override
  CoveyQuadrant classify(Task task) =>
      isImportant(task) ? CoveyQuadrant.q2 : CoveyQuadrant.q4;

  @override
  ClassificationSuggestion suggest(Task task) => ClassificationSuggestion(
    quadrant: classify(task),
    reason: 'Title length',
  );
}

void main() {
  const threeDays = Duration(days: 3);
  const millisecond = Duration(milliseconds: 1);

  late DateTime now;
  late LocalDatabase database;
  late ChangeLog changeLog;
  late MissionManager missions;
  late TaskManager tasks;
  late PrioritizationService service;

  setUp(() async {
    now = DateTime.utc(2026, 12, 31, 12);
    DateTime clock() => now;
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    final taskRecords = TaskRepository(database, changeLog, clock: clock);
    missions = MissionManager(
      ownerId: ownerId,
      missions: MissionRepository(database, changeLog, clock: clock),
      focusAreas: FocusAreaRepository(database, changeLog, clock: clock),
      tasks: taskRecords,
      clock: clock,
    );
    tasks = TaskManager(
      ownerId: ownerId,
      missions: missions,
      tasks: taskRecords,
      subtasks: SubtaskRepository(database, changeLog, clock: clock),
      checklistItems: ChecklistItemRepository(
        database,
        changeLog,
        clock: clock,
      ),
      clock: clock,
    );
    service = PrioritizationService(
      tasks: tasks,
      classifier: DefaultCoveyClassifier(clock: clock),
    );
    await insertUser(database);
    await missions.saveMissionStatement('Live deliberately');
  });

  tearDown(() => database.close());

  /// Returns the outbox as `OPERATION table/record` and empties it.
  Future<List<String>> takeOutbox() async {
    final changes = await changeLog.pending();
    await changeLog.markSent([for (final change in changes) change.changeId]);
    return [
      for (final change in changes)
        '${change.operation.sqlName} ${change.tableName}/${change.recordId}',
    ];
  }

  /// Creates a task that is due after [dueIn], if given, and returns its id.
  Future<String> addTask({
    String title = 'Write report',
    Priority priority = Priority.medium,
    Duration? dueIn,
    String? focusAreaId,
  }) async {
    final task = await tasks.createTask(
      TaskData(
        title: title,
        priority: priority,
        dueDate: dueIn == null ? null : now.add(dueIn),
        missionStatementId: focusAreaId == null ? missionId : null,
        focusAreaId: focusAreaId,
      ),
    );
    await takeOutbox();
    return task.id;
  }

  Future<void> archive(String id) async {
    await tasks.changeStatus(id, TaskStatus.inProgress);
    await tasks.changeStatus(id, TaskStatus.completed);
    await tasks.archiveTask(id);
    await takeOutbox();
  }

  Future<CoveyQuadrant?> storedQuadrant(String id) async =>
      (await tasks.getTaskById(id))!.quadrant;

  /// The ids in every quadrant of the view.
  Future<Map<CoveyQuadrant, Set<String>>> view({
    String? focusAreaId,
    String? contextId,
  }) async => {
    for (final MapEntry(:key, :value) in (await service.getQuadrantView(
      focusAreaId: focusAreaId,
      contextId: contextId,
    )).entries)
      key: {for (final task in value) task.id},
  };

  Map<CoveyQuadrant, Set<String>> viewOf({
    Set<String> q1 = const {},
    Set<String> q2 = const {},
    Set<String> q3 = const {},
    Set<String> q4 = const {},
  }) => {
    CoveyQuadrant.q1: q1,
    CoveyQuadrant.q2: q2,
    CoveyQuadrant.q3: q3,
    CoveyQuadrant.q4: q4,
  };

  final throwsNoSuggestion = throwsA(isA<NoPendingSuggestionException>());
  final throwsStateError = throwsA(isA<TaskStateException>());

  group('the default classifier', () {
    for (final (description, dueIn, priority, quadrant, reason) in [
      (
        'due soon, high priority',
        const Duration(days: 1),
        Priority.high,
        CoveyQuadrant.q1,
        'Urgent: due in less than 3 days. Important: high priority.',
      ),
      (
        'due soon, medium priority',
        const Duration(days: 1),
        Priority.medium,
        CoveyQuadrant.q1,
        'Urgent: due in less than 3 days. Important: medium priority.',
      ),
      (
        'due later, high priority',
        const Duration(days: 10),
        Priority.high,
        CoveyQuadrant.q2,
        'Not urgent: due in 3 days or more. Important: high priority.',
      ),
      (
        'due soon, low priority',
        const Duration(days: 1),
        Priority.low,
        CoveyQuadrant.q3,
        'Urgent: due in less than 3 days. Not important: low priority.',
      ),
      (
        'due later, low priority',
        const Duration(days: 10),
        Priority.low,
        CoveyQuadrant.q4,
        'Not urgent: due in 3 days or more. Not important: low priority.',
      ),
      (
        'overdue, medium priority',
        const Duration(days: -5),
        Priority.medium,
        CoveyQuadrant.q1,
        'Urgent: overdue. Important: medium priority.',
      ),
      (
        'overdue, low priority',
        const Duration(days: -5),
        Priority.low,
        CoveyQuadrant.q3,
        'Urgent: overdue. Not important: low priority.',
      ),
      (
        'UC-3 1a: no due date, high priority',
        null,
        Priority.high,
        CoveyQuadrant.q2,
        'Not urgent: no due date. Important: high priority.',
      ),
      (
        'UC-3 1a: no due date, low priority',
        null,
        Priority.low,
        CoveyQuadrant.q4,
        'Not urgent: no due date. Not important: low priority.',
      ),
      (
        'due in exactly 3 days',
        threeDays,
        Priority.medium,
        CoveyQuadrant.q2,
        'Not urgent: due in 3 days or more. Important: medium priority.',
      ),
      (
        'due in 1 ms less than 3 days',
        threeDays - millisecond,
        Priority.medium,
        CoveyQuadrant.q1,
        'Urgent: due in less than 3 days. Important: medium priority.',
      ),
    ]) {
      test('$description: ${quadrant.sqlName}', () async {
        final id = await addTask(dueIn: dueIn, priority: priority);

        final suggestion = await service.suggestQuadrant(id);

        expect(suggestion.quadrant, quadrant);
        expect(suggestion.reason, reason);
        final task = (await tasks.getTaskById(id))!;
        final classifier = DefaultCoveyClassifier(clock: () => now);
        expect(classifier.classify(task), quadrant);
        expect(classifier.isUrgent(task), reason.startsWith('Urgent'));
        expect(classifier.isImportant(task), priority != Priority.low);
      });
    }

    test('uses the current time by default', () async {
      now = DateTime.now().toUtc();
      final soon = await addTask(dueIn: const Duration(days: 2));
      final later = await addTask(dueIn: const Duration(days: 4));
      final defaults = PrioritizationService(tasks: tasks);

      expect((await defaults.suggestQuadrant(soon)).quadrant, CoveyQuadrant.q1);
      expect(
        (await defaults.suggestQuadrant(later)).quadrant,
        CoveyQuadrant.q2,
      );
    });
  });

  test('UC-3 4b: an ignored suggestion changes nothing', () async {
    final listener = RecordingListener();
    final id = await addTask(dueIn: const Duration(days: 1));
    tasks.subscribe(listener);

    await service.suggestQuadrant(id);

    expect(await storedQuadrant(id), isNull);
    expect(await view(), viewOf());
    expect(await takeOutbox(), isEmpty);
    expect(listener.received, isEmpty);
  });

  group('accepting a suggestion', () {
    test('applies it through the TaskManager', () async {
      final listener = RecordingListener();
      final id = await addTask(dueIn: const Duration(days: 1));
      tasks.subscribe(listener);
      await service.suggestQuadrant(id);

      final accepted = await service.acceptSuggestion(id);

      expect(accepted.quadrant, CoveyQuadrant.q1);
      expect(await storedQuadrant(id), CoveyQuadrant.q1);
      expect(await view(), viewOf(q1: {id}));
      expect(await takeOutbox(), ['UPSERT task/$id']);
      expect(listener.received.single.quadrant, CoveyQuadrant.q1);
    });

    test('applies what was suggested, even if time has passed', () async {
      final id = await addTask(dueIn: threeDays);
      await service.suggestQuadrant(id);
      now = now.add(const Duration(hours: 1));

      await service.acceptSuggestion(id);

      expect(await storedQuadrant(id), CoveyQuadrant.q2);
      expect((await service.suggestQuadrant(id)).quadrant, CoveyQuadrant.q1);
    });

    test('applies the latest of several suggestions', () async {
      final id = await addTask(dueIn: threeDays);
      await service.suggestQuadrant(id);
      now = now.add(const Duration(hours: 1));
      await service.suggestQuadrant(id);

      expect((await service.acceptSuggestion(id)).quadrant, CoveyQuadrant.q1);
    });

    test('needs a suggestion for that task', () async {
      final id = await addTask();
      final other = await addTask();
      await service.suggestQuadrant(other);

      await expectLater(service.acceptSuggestion(id), throwsNoSuggestion);

      expect(await storedQuadrant(id), isNull);
      expect(await takeOutbox(), isEmpty);
    });

    test('works only once', () async {
      final id = await addTask();
      await service.suggestQuadrant(id);
      await service.acceptSuggestion(id);
      await takeOutbox();

      await expectLater(service.acceptSuggestion(id), throwsNoSuggestion);

      expect(await takeOutbox(), isEmpty);
    });
  });

  group('UC-3 4a: the user', () {
    test('can override a suggestion, which drops it', () async {
      final id = await addTask(dueIn: const Duration(days: 1));
      await service.suggestQuadrant(id);

      final overridden = await service.setQuadrant(id, CoveyQuadrant.q4);

      expect(overridden.quadrant, CoveyQuadrant.q4);
      expect(await view(), viewOf(q4: {id}));
      expect(await takeOutbox(), ['UPSERT task/$id']);
      await expectLater(service.acceptSuggestion(id), throwsNoSuggestion);
      expect(await storedQuadrant(id), CoveyQuadrant.q4);
    });

    test('can move a task and unclassify it', () async {
      final id = await addTask();

      await service.setQuadrant(id, CoveyQuadrant.q1);
      expect(await view(), viewOf(q1: {id}));
      await service.setQuadrant(id, CoveyQuadrant.q3);
      expect(await view(), viewOf(q3: {id}));
      await service.setQuadrant(id, null);
      expect(await view(), viewOf());
      expect(await storedQuadrant(id), isNull);
    });
  });

  group('the quadrant view', () {
    test('has all quadrants even without tasks', () async {
      expect(await view(), viewOf());
    });

    test('leaves out unclassified and archived tasks', () async {
      final ids = <CoveyQuadrant, String>{
        for (final quadrant in CoveyQuadrant.values) quadrant: await addTask(),
      };
      for (final MapEntry(key: quadrant, value: id) in ids.entries) {
        await service.setQuadrant(id, quadrant);
      }
      await addTask(title: 'Unclassified');
      final archived = await addTask(title: 'Archived');
      await service.setQuadrant(archived, CoveyQuadrant.q1);
      await archive(archived);

      expect(await view(), {
        for (final MapEntry(key: quadrant, value: id) in ids.entries)
          quadrant: {id},
      });
    });

    test('can be restricted to a Focus Area or Context', () async {
      final area = await missions.addFocusArea('Health');
      final inArea = await addTask(focusAreaId: area.id);
      final atHome = await addTask();
      final unclassified = await addTask(focusAreaId: area.id);
      await service.setQuadrant(inArea, CoveyQuadrant.q1);
      await service.setQuadrant(atHome, CoveyQuadrant.q2);
      await database
          .into(database.contexts)
          .insert(
            ContextsCompanion.insert(
              id: 'home',
              ownerId: ownerId,
              name: '@home',
              updatedAt: now,
            ),
          );
      for (final id in [atHome, unclassified]) {
        await database
            .into(database.taskContexts)
            .insert(
              TaskContextsCompanion.insert(
                taskId: id,
                contextId: 'home',
                ownerId: ownerId,
                updatedAt: now,
              ),
            );
      }

      expect(await view(), viewOf(q1: {inArea}, q2: {atHome}));
      expect(await view(focusAreaId: area.id), viewOf(q1: {inArea}));
      expect(await view(contextId: 'home'), viewOf(q2: {atHome}));
      expect(await view(focusAreaId: area.id, contextId: 'home'), viewOf());
    });
  });

  test('DG-6: the classifier can be replaced', () async {
    final custom = PrioritizationService(
      tasks: tasks,
      classifier: TitleLengthClassifier(),
    );
    final long = await addTask(dueIn: Duration.zero, priority: Priority.low);
    final short = await addTask(title: 'Run', dueIn: Duration.zero);

    final suggestion = await custom.suggestQuadrant(long);
    expect(suggestion.quadrant, CoveyQuadrant.q2);
    expect(suggestion.reason, 'Title length');
    expect((await custom.suggestQuadrant(short)).quadrant, CoveyQuadrant.q4);
    expect((await custom.acceptSuggestion(long)).quadrant, CoveyQuadrant.q2);
  });

  group('rejects', () {
    test('unknown tasks', () async {
      final throwsNotFound = throwsA(
        isA<TaskNotFoundException>().having(
          (e) => e.taskId,
          'taskId',
          'unknown',
        ),
      );

      await expectLater(service.suggestQuadrant('unknown'), throwsNotFound);
      await expectLater(
        service.setQuadrant('unknown', CoveyQuadrant.q1),
        throwsNotFound,
      );
      await expectLater(
        service.acceptSuggestion('unknown'),
        throwsNoSuggestion,
      );
    });

    test('a suggestion for a task deleted in the meantime', () async {
      final id = await addTask();
      await service.suggestQuadrant(id);
      await tasks.deleteTask(id);

      await expectLater(
        service.acceptSuggestion(id),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('archived tasks', () async {
      final id = await addTask();
      await service.suggestQuadrant(id);
      await archive(id);

      await expectLater(service.acceptSuggestion(id), throwsStateError);
      await expectLater(service.suggestQuadrant(id), throwsStateError);
      await expectLater(
        service.setQuadrant(id, CoveyQuadrant.q1),
        throwsStateError,
      );

      expect(await storedQuadrant(id), isNull);
      expect(await takeOutbox(), isEmpty);
    });
  });
}
