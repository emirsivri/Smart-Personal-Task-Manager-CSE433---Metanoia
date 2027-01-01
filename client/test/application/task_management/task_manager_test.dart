import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

const otherOwnerId = '00000000-0000-4000-8000-000000000002';

/// Records every task it is notified about.
class RecordingListener implements TaskChangedListener {
  final received = <Task>[];

  @override
  Future<void> onTaskChanged(Task task) async => received.add(task);
}

class FailingListener implements TaskChangedListener {
  @override
  void onTaskChanged(Task task) => throw StateError('listener failed');
}

void main() {
  final now = DateTime.utc(2026, 12, 31, 12);
  final dueDate = DateTime.utc(2027, 1, 15, 17, 30);

  late LocalDatabase database;
  late ChangeLog changeLog;
  late MissionRepository missionRecords;
  late FocusAreaRepository focusAreaRecords;
  late TaskRepository taskRecords;
  late SubtaskRepository subtaskRecords;
  late ChecklistItemRepository checklistItemRecords;
  late MissionManager missions;
  late TaskManager manager;

  MissionManager missionManagerOf(String owner) => MissionManager(
    ownerId: owner,
    missions: missionRecords,
    focusAreas: focusAreaRecords,
    tasks: taskRecords,
  );

  TaskManager taskManagerOf(String owner, {required String idPrefix}) {
    var ids = 0;
    return TaskManager(
      ownerId: owner,
      missions: missionManagerOf(owner),
      tasks: taskRecords,
      subtasks: subtaskRecords,
      checklistItems: checklistItemRecords,
      clock: () => now,
      idGenerator: () => '$idPrefix${++ids}',
    );
  }

  /// Returns the outbox as `OPERATION table/record` and empties it.
  Future<List<String>> takeOutbox() async {
    final changes = await changeLog.pending();
    await changeLog.markSent([for (final change in changes) change.changeId]);
    return [
      for (final change in changes)
        '${change.operation.sqlName} ${change.tableName}/${change.recordId}',
    ];
  }

  setUp(() async {
    DateTime clock() => now;
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    missionRecords = MissionRepository(database, changeLog, clock: clock);
    focusAreaRecords = FocusAreaRepository(database, changeLog, clock: clock);
    taskRecords = TaskRepository(database, changeLog, clock: clock);
    subtaskRecords = SubtaskRepository(database, changeLog, clock: clock);
    checklistItemRecords = ChecklistItemRepository(
      database,
      changeLog,
      clock: clock,
    );
    missions = missionManagerOf(ownerId);
    manager = taskManagerOf(ownerId, idPrefix: 'id-');
    await insertUser(database);
    await missions.saveMissionStatement('Live deliberately');
    await takeOutbox();
  });

  tearDown(() => database.close());

  Future<String> addFocusArea(String name) async {
    final area = await missions.addFocusArea(name);
    await takeOutbox();
    return area.id;
  }

  /// Creates another user who has a Mission Statement.
  Future<MissionManager> addOtherUser() async {
    await database
        .into(database.userAccounts)
        .insert(
          UserAccountsCompanion.insert(
            id: otherOwnerId,
            name: 'Grace',
            email: 'grace@example.com',
            authProvider: 'LOCAL',
            updatedAt: now,
          ),
        );
    final others = missionManagerOf(otherOwnerId);
    await others.saveMissionStatement('Be kind');
    await takeOutbox();
    return others;
  }

  /// Stores a task in the given state, whatever led to it.
  Future<void> storeTask(
    String id, {
    TaskStatus status = TaskStatus.notStarted,
    bool archived = false,
    DateTime? dueDate,
    String? focusAreaId,
  }) async {
    await taskRecords.save(
      task(
        id,
        status: status.sqlName,
        archived: archived,
        dueDate: dueDate,
        focusAreaId: focusAreaId,
      ),
    );
    await takeOutbox();
  }

  Map<String, Object?> properties(Task task) => {
    'id': task.id,
    'title': task.title,
    'description': task.description,
    'dueDate': task.dueDate,
    'location': task.location,
    'priority': task.priority,
    'status': task.status,
    'quadrant': task.quadrant,
    'nextAction': task.nextAction,
    'archived': task.archived,
    'missionStatementId': task.missionStatementId,
    'focusAreaId': task.focusAreaId,
    'sourceAppointmentRef': task.sourceAppointmentRef,
  };

  /// Checks that [returned] is also what is stored.
  Future<void> expectStored(Task returned) async => expect(
    properties((await manager.getTaskById(returned.id))!),
    properties(returned),
  );

  /// Checks that [request] fails with [error] and writes nothing.
  Future<void> expectRejected(
    Future<Object?> Function() request,
    Matcher error,
  ) async {
    await expectLater(request(), throwsA(error));
    expect(await takeOutbox(), isEmpty);
  }

  Matcher invalid(Set<String> fields) => isA<TaskValidationException>().having(
    (e) => e.missingOrInvalidFields,
    'missingOrInvalidFields',
    fields,
  );

  final isStateError = isA<TaskStateException>();
  final isTaskNotFound = isA<TaskNotFoundException>();

  const missionTask = TaskData(
    title: 'Write report',
    priority: Priority.medium,
    missionStatementId: missionId,
  );

  group('UC-2: a task', () {
    test('can be created for the Mission Statement', () async {
      final created = await manager.createTask(
        TaskData(
          title: ' Write report ',
          description: ' Ten pages ',
          dueDate: dueDate.toLocal(),
          location: 'Library',
          priority: Priority.high,
          missionStatementId: missionId,
          sourceAppointmentRef: 'appointment-1',
        ),
      );

      expect(properties(created), {
        'id': 'id-1',
        'title': 'Write report',
        'description': 'Ten pages',
        'dueDate': dueDate,
        'location': 'Library',
        'priority': Priority.high,
        'status': TaskStatus.notStarted,
        'quadrant': null,
        'nextAction': false,
        'archived': false,
        'missionStatementId': missionId,
        'focusAreaId': null,
        'sourceAppointmentRef': 'appointment-1',
      });
      await expectStored(created);
      expect(await takeOutbox(), ['UPSERT task/id-1']);
    });

    test('can be created for a Focus Area', () async {
      final areaId = await addFocusArea('Health');

      final created = await manager.createTask(
        TaskData(title: 'Run', priority: Priority.low, focusAreaId: areaId),
      );

      expect(created.focusAreaId, areaId);
      expect(created.missionStatementId, isNull);
      expect(created.status, TaskStatus.notStarted);
      await expectStored(created);
      expect(await takeOutbox(), ['UPSERT task/id-1']);
    });

    test('can be updated without losing its state', () async {
      final areaId = await addFocusArea('Health');
      await storeTask('task');
      await taskRecords.save(task('task', version: 7));
      await manager.changeStatus('task', TaskStatus.inProgress);
      await manager.setQuadrant('task', CoveyQuadrant.q2);
      await manager.setNextAction('task', true);
      await takeOutbox();

      final updated = await manager.updateTask(
        'task',
        TaskData(
          title: 'Run',
          description: 'Slowly',
          dueDate: dueDate,
          location: 'Park',
          priority: Priority.low,
          focusAreaId: areaId,
        ),
      );

      expect(properties(updated), {
        'id': 'task',
        'title': 'Run',
        'description': 'Slowly',
        'dueDate': dueDate,
        'location': 'Park',
        'priority': Priority.low,
        'status': TaskStatus.inProgress,
        'quadrant': CoveyQuadrant.q2,
        'nextAction': true,
        'archived': false,
        'missionStatementId': null,
        'focusAreaId': areaId,
        'sourceAppointmentRef': null,
      });
      await expectStored(updated);
      expect((await changeLog.pending()).single.baseVersion, 7);

      final movedBack = await manager.updateTask('task', missionTask);
      expect(movedBack.missionStatementId, missionId);
      expect(movedBack.focusAreaId, isNull);
      expect(movedBack.dueDate, isNull);
      expect(movedBack.location, isNull);
      await expectStored(movedBack);
    });

    test('can be deleted with everything that belongs to it', () async {
      await storeTask('task');
      final subtask = await manager.addSubtask('task', 'Outline');
      final item = await manager.addChecklistItem('task', 'Check figures');
      await takeOutbox();

      await manager.deleteTask('task');

      expect(await manager.getTaskById('task'), isNull);
      expect(await manager.findTasks(), isEmpty);
      expect(await manager.getSubtasks('task'), isEmpty);
      expect(await manager.getChecklistItems('task'), isEmpty);
      expect(
        await takeOutbox(),
        unorderedEquals([
          'DELETE subtask/${subtask.id}',
          'DELETE checklist_item/${item.id}',
          'DELETE task/task',
        ]),
      );
    });

    test('can be deleted when it is archived', () async {
      await storeTask('task', status: TaskStatus.completed, archived: true);

      await manager.deleteTask('task');

      expect(await manager.getTaskById('task'), isNull);
    });

    test('must exist', () async {
      expect(await manager.getTaskById('unknown'), isNull);
      expect(await manager.getSubtasks('unknown'), isEmpty);
      expect(await manager.getChecklistItems('unknown'), isEmpty);
      for (final request in <Future<Object?> Function()>[
        () => manager.updateTask('unknown', missionTask),
        () => manager.deleteTask('unknown'),
        () => manager.archiveTask('unknown'),
        () => manager.changeStatus('unknown', TaskStatus.inProgress),
        () => manager.setQuadrant('unknown', CoveyQuadrant.q1),
        () => manager.setNextAction('unknown', true),
        () => manager.addSubtask('unknown', 'Outline'),
        () => manager.addChecklistItem('unknown', 'Check figures'),
      ]) {
        await expectRejected(request, isTaskNotFound);
      }
    });
  });

  test('tasks can be filtered', () async {
    final areaId = await addFocusArea('Health');
    await storeTask('plain');
    await storeTask('area', focusAreaId: areaId);
    await storeTask('due', dueDate: dueDate);
    await storeTask('done', status: TaskStatus.completed);
    await storeTask('archived', status: TaskStatus.completed, archived: true);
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
    await database
        .into(database.taskContexts)
        .insert(
          TaskContextsCompanion.insert(
            taskId: 'plain',
            contextId: 'home',
            ownerId: ownerId,
            updatedAt: now,
          ),
        );

    Future<Set<String>> find([TaskFilter? filter]) async => {
      for (final task in await manager.findTasks(filter)) task.id,
    };

    expect(await find(), {'plain', 'area', 'due', 'done'});
    expect(await find(const TaskFilter()), {'plain', 'area', 'due', 'done'});
    expect(await find(TaskFilter(focusAreaId: areaId)), {'area'});
    expect(await find(const TaskFilter(contextId: 'home')), {'plain'});
    expect(await find(TaskFilter(dueBefore: dueDate)), isEmpty);
    expect(
      await find(
        TaskFilter(dueBefore: dueDate.add(const Duration(seconds: 1))),
      ),
      {'due'},
    );
    expect(await find(const TaskFilter(status: TaskStatus.completed)), {
      'done',
    });
    expect(
      await find(
        const TaskFilter(status: TaskStatus.completed, includeArchived: true),
      ),
      {'done', 'archived'},
    );
  });

  group('UC-2 5a: a task is rejected', () {
    /// Checks both creating a task and updating an existing one.
    Future<void> expectInvalid(TaskData data, Set<String> fields) async {
      await storeTask('existing');
      final before = properties((await manager.getTaskById('existing'))!);

      await expectRejected(() => manager.createTask(data), invalid(fields));
      await expectRejected(
        () => manager.updateTask('existing', data),
        invalid(fields),
      );

      final stored = (await manager.findTasks()).single;
      expect(properties(stored), before);
    }

    for (final blank in ['', ' \t\n ']) {
      test('with the title "${Uri.encodeComponent(blank)}"', () async {
        await expectInvalid(
          TaskData(
            title: blank,
            priority: Priority.medium,
            missionStatementId: missionId,
          ),
          {'title'},
        );
      });
    }

    test('without a link', () async {
      await expectInvalid(
        const TaskData(title: 'Run', priority: Priority.medium),
        {'missionStatementId', 'focusAreaId'},
      );
    });

    test('with both links', () async {
      await expectInvalid(
        TaskData(
          title: 'Run',
          priority: Priority.medium,
          missionStatementId: missionId,
          focusAreaId: await addFocusArea('Health'),
        ),
        {'missionStatementId', 'focusAreaId'},
      );
    });

    test('reporting all invalid fields at once', () async {
      await expectInvalid(
        const TaskData(title: '', priority: Priority.medium),
        {'title', 'missionStatementId', 'focusAreaId'},
      );
    });

    test('with an unknown Mission Statement', () async {
      await expectInvalid(
        const TaskData(
          title: 'Run',
          priority: Priority.medium,
          missionStatementId: 'unknown',
        ),
        {'missionStatementId'},
      );
    });

    test('while there is no Mission Statement', () async {
      await missionRecords.delete(missionId);
      await takeOutbox();

      await expectRejected(
        () => manager.createTask(missionTask),
        invalid({'missionStatementId'}),
      );
      expect(await manager.findTasks(), isEmpty);
    });

    test('with an unknown, removed or foreign Focus Area', () async {
      final removedId = await addFocusArea('Health');
      await missions.removeFocusArea(removedId);
      final others = await addOtherUser();
      final foreign = await others.addFocusArea('Family');
      await takeOutbox();

      for (final areaId in ['unknown', removedId, foreign.id]) {
        await expectInvalid(
          TaskData(
            title: 'Run',
            priority: Priority.medium,
            focusAreaId: areaId,
          ),
          {'focusAreaId'},
        );
      }
    });
  });

  group('RAD Figure 3:', () {
    const allowed = {
      (TaskStatus.notStarted, TaskStatus.inProgress),
      (TaskStatus.notStarted, TaskStatus.deferred),
      (TaskStatus.inProgress, TaskStatus.notStarted),
      (TaskStatus.inProgress, TaskStatus.completed),
      (TaskStatus.inProgress, TaskStatus.deferred),
      (TaskStatus.deferred, TaskStatus.inProgress),
      (TaskStatus.completed, TaskStatus.inProgress),
    };

    test('the allowed next statuses are reported', () async {
      for (final from in TaskStatus.values) {
        await storeTask(from.sqlName, status: from);
        final task = (await manager.getTaskById(from.sqlName))!;
        expect(manager.allowedNextStatuses(task), {
          for (final (start, end) in allowed)
            if (start == from) end,
        });
        expect(manager.canArchive(task), from == TaskStatus.completed);
      }
      await storeTask('old', status: TaskStatus.completed, archived: true);
      final archived = (await manager.getTaskById('old'))!;
      expect(manager.allowedNextStatuses(archived), isEmpty);
      expect(manager.canArchive(archived), isFalse);
    });

    for (final from in TaskStatus.values) {
      for (final to in TaskStatus.values) {
        final change = '${from.sqlName} -> ${to.sqlName}';
        if (from == to) {
          test('$change changes nothing', () async {
            await storeTask('task', status: from);
            final listener = RecordingListener();
            manager.subscribe(listener);

            final unchanged = await manager.changeStatus('task', to);

            expect(unchanged.status, from);
            expect(listener.received, isEmpty);
            expect(await takeOutbox(), isEmpty);
          });
        } else if (allowed.contains((from, to))) {
          test('$change is allowed', () async {
            await storeTask('task', status: from);

            final changed = await manager.changeStatus('task', to);

            expect(changed.status, to);
            await expectStored(changed);
            expect(await takeOutbox(), ['UPSERT task/task']);
          });
        } else {
          test('$change is rejected', () async {
            await storeTask('task', status: from);

            await expectRejected(
              () => manager.changeStatus('task', to),
              isStateError,
            );
            expect((await manager.getTaskById('task'))!.status, from);
          });
        }
      }
    }

    test('a task is not reopened for a removed Focus Area', () async {
      final areaId = await addFocusArea('Health');
      await storeTask(
        'task',
        status: TaskStatus.inProgress,
        focusAreaId: areaId,
      );
      await manager.changeStatus('task', TaskStatus.completed);
      await missions.removeFocusArea(areaId);
      await takeOutbox();

      await expectRejected(
        () => manager.changeStatus('task', TaskStatus.inProgress),
        isStateError,
      );

      await manager.updateTask('task', missionTask);
      final reopened = await manager.changeStatus(
        'task',
        TaskStatus.inProgress,
      );
      expect(reopened.status, TaskStatus.inProgress);
      await expectStored(reopened);
    });

    test('a task is reopened for an existing Focus Area', () async {
      final areaId = await addFocusArea('Health');
      await storeTask(
        'task',
        status: TaskStatus.completed,
        focusAreaId: areaId,
      );

      final reopened = await manager.changeStatus(
        'task',
        TaskStatus.inProgress,
      );

      expect(reopened.status, TaskStatus.inProgress);
    });
  });

  group('archiving', () {
    test('keeps a completed task readable', () async {
      await storeTask('task', status: TaskStatus.completed);

      final archived = await manager.archiveTask('task');

      expect(archived.archived, isTrue);
      expect(archived.status, TaskStatus.completed);
      await expectStored(archived);
      expect(await takeOutbox(), ['UPSERT task/task']);
    });

    for (final status in TaskStatus.values) {
      if (status == TaskStatus.completed) continue;
      test('is rejected for a task that is ${status.sqlName}', () async {
        await storeTask('task', status: status);

        await expectRejected(() => manager.archiveTask('task'), isStateError);
        expect((await manager.getTaskById('task'))!.archived, isFalse);
      });
    }

    test('cannot be undone or followed by changes', () async {
      await storeTask('task', status: TaskStatus.completed);
      final subtask = await manager.addSubtask('task', 'Outline');
      final item = await manager.addChecklistItem('task', 'Check figures');
      await manager.archiveTask('task');
      await takeOutbox();

      for (final request in <Future<Object?> Function()>[
        () => manager.archiveTask('task'),
        for (final status in TaskStatus.values)
          () => manager.changeStatus('task', status),
        () => manager.updateTask('task', missionTask),
        () => manager.setQuadrant('task', CoveyQuadrant.q1),
        () => manager.setNextAction('task', true),
        () => manager.addSubtask('task', 'Draft'),
        () => manager.updateSubtaskStatus(subtask.id, TaskStatus.completed),
        () => manager.addChecklistItem('task', 'Print'),
        () => manager.toggleChecklistItem(item.id),
      ]) {
        await expectRejected(request, isStateError);
      }
    });
  });

  test('the quadrant can be set and cleared', () async {
    await manager.createTask(
      TaskData(
        title: 'Write report',
        description: 'Ten pages',
        dueDate: dueDate,
        location: 'Library',
        priority: Priority.high,
        missionStatementId: missionId,
        sourceAppointmentRef: 'appointment-1',
      ),
    );
    await manager.setNextAction('id-1', true);
    final before = properties((await manager.getTaskById('id-1'))!);

    for (final quadrant in [...CoveyQuadrant.values, null]) {
      final changed = await manager.setQuadrant('id-1', quadrant);

      expect(properties(changed), {...before, 'quadrant': quadrant});
      await expectStored(changed);
    }
  });

  test('the next action mark can be set and cleared', () async {
    await storeTask('task');

    for (final nextAction in [true, false]) {
      final changed = await manager.setNextAction('task', nextAction);

      expect(changed.nextAction, nextAction);
      await expectStored(changed);
      expect(await takeOutbox(), ['UPSERT task/task']);
    }
  });

  group('Subtasks', () {
    setUp(() => storeTask('task'));

    test('are appended in order', () async {
      for (final title in [' Outline ', 'Draft', 'Review']) {
        await manager.addSubtask('task', title);
      }

      final subtasks = await manager.getSubtasks('task');
      expect(
        [for (final s in subtasks) (s.id, s.taskId, s.title, s.position)],
        [
          ('id-1', 'task', 'Outline', 0),
          ('id-2', 'task', 'Draft', 1),
          ('id-3', 'task', 'Review', 2),
        ],
      );
      expect({for (final s in subtasks) s.status}, {TaskStatus.notStarted});
      expect(await takeOutbox(), [
        for (var i = 1; i <= 3; i++) 'UPSERT subtask/id-$i',
      ]);
    });

    test('do not reuse the last position after a gap', () async {
      await manager.addSubtask('task', 'Outline');
      await manager.addSubtask('task', 'Draft');
      await subtaskRecords.delete('id-1');

      expect((await manager.addSubtask('task', 'Review')).position, 2);
    });

    test('need a title', () async {
      for (final blank in ['', ' \t\n ']) {
        await expectRejected(
          () => manager.addSubtask('task', blank),
          invalid({'title'}),
        );
      }
    });

    test('can change their status', () async {
      final subtask = await manager.addSubtask('task', 'Outline');
      await takeOutbox();

      final updated = await manager.updateSubtaskStatus(
        subtask.id,
        TaskStatus.completed,
      );

      expect(updated.status, TaskStatus.completed);
      expect(updated.title, 'Outline');
      final stored = (await manager.getSubtasks('task')).single;
      expect(stored.status, TaskStatus.completed);
      expect(await takeOutbox(), ['UPSERT subtask/${subtask.id}']);
    });

    test('must exist', () async {
      await expectRejected(
        () => manager.updateSubtaskStatus('unknown', TaskStatus.completed),
        isA<SubtaskNotFoundException>(),
      );
    });
  });

  group('ChecklistItems', () {
    setUp(() => storeTask('task'));

    test('are appended in order', () async {
      for (final text in [' Figures ', 'Spelling', 'Print']) {
        await manager.addChecklistItem('task', text);
      }

      final items = await manager.getChecklistItems('task');
      expect(
        [for (final i in items) (i.id, i.taskId, i.text, i.done, i.position)],
        [
          ('id-1', 'task', 'Figures', false, 0),
          ('id-2', 'task', 'Spelling', false, 1),
          ('id-3', 'task', 'Print', false, 2),
        ],
      );
      expect(await takeOutbox(), [
        for (var i = 1; i <= 3; i++) 'UPSERT checklist_item/id-$i',
      ]);
    });

    test('need a text', () async {
      for (final blank in ['', ' \t\n ']) {
        await expectRejected(
          () => manager.addChecklistItem('task', blank),
          invalid({'text'}),
        );
      }
    });

    test('can be checked and unchecked', () async {
      final item = await manager.addChecklistItem('task', 'Check figures');
      await takeOutbox();

      for (final done in [true, false]) {
        expect((await manager.toggleChecklistItem(item.id)).done, done);
        expect((await manager.getChecklistItems('task')).single.done, done);
        expect(await takeOutbox(), ['UPSERT checklist_item/${item.id}']);
      }
    });

    test('must exist', () async {
      await expectRejected(
        () => manager.toggleChecklistItem('unknown'),
        isA<ChecklistItemNotFoundException>(),
      );
    });
  });

  group('listeners', () {
    test('are notified of every change to a task', () async {
      final listener = RecordingListener();
      // Subscribing twice has no further effect.
      manager
        ..subscribe(listener)
        ..subscribe(listener);

      final changes = [
        await manager.createTask(missionTask),
        await manager.updateTask('id-1', missionTask),
        await manager.changeStatus('id-1', TaskStatus.inProgress),
        await manager.setQuadrant('id-1', CoveyQuadrant.q1),
        await manager.setNextAction('id-1', true),
        await manager.changeStatus('id-1', TaskStatus.completed),
        await manager.archiveTask('id-1'),
      ];
      await manager.deleteTask('id-1');

      expect(
        [for (final task in listener.received) properties(task)],
        [
          for (final task in changes) properties(task),
          // The last state of the deleted task.
          properties(changes.last),
        ],
      );
    });

    test('are not notified of rejected changes', () async {
      await storeTask('task');
      final listener = RecordingListener();
      manager.subscribe(listener);

      await expectRejected(() => manager.archiveTask('task'), isStateError);

      expect(listener.received, isEmpty);
    });

    test('are not notified after unsubscribing', () async {
      final leaving = RecordingListener();
      final staying = RecordingListener();
      manager
        ..subscribe(leaving)
        ..subscribe(staying)
        ..unsubscribe(leaving);

      await manager.createTask(missionTask);

      expect(leaving.received, isEmpty);
      expect(staying.received, hasLength(1));
    });

    test('cannot make a stored change fail', () async {
      final listener = RecordingListener();
      manager
        ..subscribe(FailingListener())
        ..subscribe(listener);
      final reported = <Object>[];
      final created = Completer<Task>();

      runZonedGuarded(
        () => created.complete(manager.createTask(missionTask)),
        (error, _) => reported.add(error),
      );

      await expectStored(await created.future);
      expect(listener.received, hasLength(1));
      expect(reported, [isStateErrorFromListener]);
    });
  });

  test('records of another user are out of reach', () async {
    await addOtherUser();
    final areaId = await addFocusArea('Health');
    final created = await manager.createTask(
      TaskData(title: 'Run', priority: Priority.low, focusAreaId: areaId),
    );
    final subtask = await manager.addSubtask(created.id, 'Warm up');
    final item = await manager.addChecklistItem(created.id, 'Shoes');
    await takeOutbox();
    final other = taskManagerOf(otherOwnerId, idPrefix: 'other-');

    expect(await other.getTaskById(created.id), isNull);
    expect(await other.findTasks(), isEmpty);
    expect(await other.findTasks(TaskFilter(focusAreaId: areaId)), isEmpty);
    expect(await other.getSubtasks(created.id), isEmpty);
    expect(await other.getChecklistItems(created.id), isEmpty);
    const data = TaskData(
      title: 'Mine now',
      priority: Priority.low,
      missionStatementId: otherOwnerId,
    );
    for (final request in <Future<Object?> Function()>[
      () => other.updateTask(created.id, data),
      () => other.deleteTask(created.id),
      () => other.archiveTask(created.id),
      () => other.changeStatus(created.id, TaskStatus.inProgress),
      () => other.setQuadrant(created.id, CoveyQuadrant.q1),
      () => other.setNextAction(created.id, true),
      () => other.addSubtask(created.id, 'Stretch'),
      () => other.addChecklistItem(created.id, 'Water'),
    ]) {
      await expectRejected(request, isTaskNotFound);
    }
    await expectRejected(
      () => other.updateSubtaskStatus(subtask.id, TaskStatus.completed),
      isA<SubtaskNotFoundException>(),
    );
    await expectRejected(
      () => other.toggleChecklistItem(item.id),
      isA<ChecklistItemNotFoundException>(),
    );

    await other.createTask(data);
    expect((await manager.findTasks()).single.id, created.id);
  });
}

final isStateErrorFromListener = isA<StateError>().having(
  (e) => e.message,
  'message',
  'listener failed',
);
