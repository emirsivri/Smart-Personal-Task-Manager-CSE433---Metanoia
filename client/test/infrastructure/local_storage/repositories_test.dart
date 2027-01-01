import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../support/records.dart';

void main() {
  final now = DateTime.utc(2026, 12, 31, 12);

  late LocalDatabase database;
  late ChangeLog changeLog;
  late MissionRepository missions;
  late FocusAreaRepository focusAreas;
  late TaskRepository tasks;
  late SubtaskRepository subtasks;
  late ChecklistItemRepository checklistItems;
  late InboxItemRepository inboxItems;
  late ContextRepository contexts;
  late TaskContextRepository taskContexts;
  late TimeSpentEntryRepository timeEntries;

  setUp(() {
    DateTime clock() => now;
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    missions = MissionRepository(database, changeLog, clock: clock);
    focusAreas = FocusAreaRepository(database, changeLog, clock: clock);
    tasks = TaskRepository(database, changeLog, clock: clock);
    subtasks = SubtaskRepository(database, changeLog, clock: clock);
    checklistItems = ChecklistItemRepository(database, changeLog, clock: clock);
    inboxItems = InboxItemRepository(database, changeLog, clock: clock);
    contexts = ContextRepository(database, changeLog, clock: clock);
    taskContexts = TaskContextRepository(database, changeLog, clock: clock);
    timeEntries = TimeSpentEntryRepository(database, changeLog, clock: clock);
  });

  tearDown(() => database.close());

  /// The outbox as `OPERATION table/record`.
  Future<List<String>> outbox() async => [
    for (final change in await changeLog.pending())
      '${change.operation.sqlName} ${change.tableName}/${change.recordId}',
  ];

  Future<void> clearOutbox() async => changeLog.markSent([
    for (final change in await changeLog.pending()) change.changeId,
  ]);

  /// Saves and deletes [record], checking the stored row and outbox each time.
  Future<void> checkSaveAndDelete<R, F>(
    Repository<R, F> repository, {
    required R record,
    required String id,
    required String tableName,
    required Map<String, dynamic> Function(R) toJson,
  }) async {
    await repository.save(record);

    final saved = await repository.findById(id);
    final savedChange = (await changeLog.pending()).single;
    expect(toJson(saved as R), {
      ...toJson(record),
      'updated_at': now.toIso8601String(),
    });
    expect(savedChange.tableName, tableName);
    expect(savedChange.recordId, id);
    expect(savedChange.operation, ChangeOperation.upsert);
    expect(savedChange.payload, toJson(saved));
    expect(savedChange.baseVersion, 0);
    expect(savedChange.createdAt, now);

    await clearOutbox();
    await repository.delete(id);

    expect(await repository.findById(id), isNull);
    expect(await repository.findAll(), isEmpty);
    final tombstone = await repository.findById(id, includeDeleted: true);
    expect(await repository.findAll(includeDeleted: true), [tombstone]);
    final deletedChange = (await changeLog.pending()).single;
    expect(deletedChange.operation, ChangeOperation.delete);
    expect(deletedChange.recordId, id);
    expect(deletedChange.payload, {...toJson(saved), 'deleted': true});

    await clearOutbox();
    await repository.delete(id);
    expect(await outbox(), isEmpty, reason: 'deleting twice changes nothing');
  }

  group('save and delete keep entity and outbox in step for', () {
    test('MissionStatement', () async {
      await insertUser(database);
      await checkSaveAndDelete(
        missions,
        record: missionStatement(),
        id: missionId,
        tableName: 'mission_statement',
        toJson: (record) => record.toJson(),
      );
    });

    test('FocusArea', () async {
      await insertUserAndMission(database);
      await checkSaveAndDelete(
        focusAreas,
        record: focusArea('f1'),
        id: 'f1',
        tableName: 'focus_area',
        toJson: (record) => record.toJson(),
      );
    });

    test('Task', () async {
      await insertUserAndMission(database);
      await checkSaveAndDelete(
        tasks,
        record: task('t1', dueDate: createdAt),
        id: 't1',
        tableName: 'task',
        toJson: (record) => record.toJson(),
      );
    });

    test('Subtask', () async {
      await insertUserAndMission(database);
      await database.into(database.tasks).insert(task('t1'));
      await checkSaveAndDelete(
        subtasks,
        record: subtask('s1', 't1'),
        id: 's1',
        tableName: 'subtask',
        toJson: (record) => record.toJson(),
      );
    });

    test('ChecklistItem', () async {
      await insertUserAndMission(database);
      await database.into(database.tasks).insert(task('t1'));
      await checkSaveAndDelete(
        checklistItems,
        record: checklistItem('c1', 't1'),
        id: 'c1',
        tableName: 'checklist_item',
        toJson: (record) => record.toJson(),
      );
    });

    test('TimeSpentEntry', () async {
      await insertUserAndMission(database);
      await database.into(database.tasks).insert(task('t1'));
      await checkSaveAndDelete(
        timeEntries,
        record: timeSpentEntry('e1', 't1'),
        id: 'e1',
        tableName: 'time_spent_entry',
        toJson: (record) => record.toJson(),
      );
    });

    test('InboxItem', () async {
      await insertUser(database);
      await checkSaveAndDelete(
        inboxItems,
        record: inboxItem('i1'),
        id: 'i1',
        tableName: 'inbox_item',
        toJson: (record) => record.toJson(),
      );
    });

    test('Context', () async {
      await insertUser(database);
      await checkSaveAndDelete(
        contexts,
        record: contextRecord('home'),
        id: 'home',
        tableName: 'context',
        toJson: (record) => record.toJson(),
      );
    });
  });

  test('payloads use the SQL column names and plain JSON values', () async {
    await insertUserAndMission(database);
    await tasks.save(task('t1', dueDate: createdAt));

    final payload = (await changeLog.pending()).single.payload;
    expect(payload.keys, {
      for (final column in database.tasks.$columns) column.name,
    });
    expect(payload['due_date'], '2026-12-01T09:00:00.000Z');
    expect(payload['archived'], false);
    expect(payload['focus_area_id'], isNull);
  });

  test('save updates an existing row, including fields set to null', () async {
    await insertUserAndMission(database);
    await tasks.save(task('t1', dueDate: createdAt));
    await tasks.save(task('t1', title: 'Renamed', version: 4));

    final stored = (await tasks.findAll()).single;
    expect(stored.title, 'Renamed');
    expect(stored.dueDate, isNull);
    expect((await changeLog.pending()).last.baseVersion, 4);
  });

  test('save does not accept a deleted record', () async {
    await insertUserAndMission(database);
    await expectLater(
      tasks.save(task('t1').copyWith(deleted: true)),
      throwsArgumentError,
    );
    expect(await outbox(), isEmpty);
  });

  group('atomicity', () {
    setUp(() => insertUserAndMission(database));

    test('a failing transaction undoes the entity and its entry', () async {
      await expectLater(
        database.transaction(() async {
          await tasks.save(task('t1'));
          expect(await outbox(), ['UPSERT task/t1']);
          throw const FormatException('abort');
        }),
        throwsFormatException,
      );

      expect(await tasks.findById('t1'), isNull);
      expect(await outbox(), isEmpty);
    });

    test('a failing outbox write undoes the entity', () async {
      await database.customStatement('DROP TABLE change_log');

      await expectLater(
        tasks.save(task('t1')),
        throwsA(isA<SqliteException>()),
      );

      expect(await tasks.findById('t1'), isNull);
    });

    test('so does one that an enclosing transaction handles', () async {
      await database.customStatement('DROP TABLE change_log');

      await database.transaction(() async {
        try {
          await tasks.save(task('t1'));
        } on SqliteException {
          // The caller carries on and commits.
        }
      });

      expect(await tasks.findById('t1'), isNull);
    });

    test('a rejected entity leaves no entry', () async {
      final unlinked = task('t1')
          .copyWith(missionStatementId: const Value(null));

      await expectLater(tasks.save(unlinked), throwsA(isA<SqliteException>()));

      expect(await outbox(), isEmpty);
    });

    test('a failing task deletion leaves its children alone', () async {
      await tasks.save(task('t1'));
      await subtasks.save(subtask('s1', 't1'));
      await timeEntries.save(timeSpentEntry('e1', 't1'));
      await clearOutbox();
      await database.customStatement(
        'CREATE TRIGGER fail_task BEFORE UPDATE ON task '
        "BEGIN SELECT RAISE(ABORT, 'fail'); END",
      );

      await expectLater(tasks.delete('t1'), throwsA(isA<SqliteException>()));

      expect(await tasks.findById('t1'), isNotNull);
      expect(await subtasks.findById('s1'), isNotNull);
      expect(await timeEntries.findById('e1'), isNotNull);
      expect(await outbox(), isEmpty);
    });
  });

  test('deleting a task deletes its own children only', () async {
    await insertUserAndMission(database);
    for (final id in ['1', '2']) {
      await tasks.save(task('t$id'));
      await subtasks.save(subtask('s$id', 't$id'));
      await checklistItems.save(checklistItem('c$id', 't$id'));
      await timeEntries.save(timeSpentEntry('e$id', 't$id'));
    }
    await clearOutbox();

    await tasks.delete('t1');

    expect((await tasks.findAll()).single.id, 't2');
    expect((await subtasks.findAll()).single.id, 's2');
    expect((await checklistItems.findAll()).single.id, 'c2');
    expect((await timeEntries.findAll()).single.id, 'e2');
    expect(await outbox(), [
      'DELETE subtask/s1',
      'DELETE checklist_item/c1',
      'DELETE time_spent_entry/e1',
      'DELETE task/t1',
    ]);
    final child = await subtasks.findById('s1', includeDeleted: true);
    expect(child?.updatedAt, now);
  });

  group('TaskContextRepository', () {
    setUp(() async {
      await insertUserAndMission(database);
      for (final id in ['t1', 't2']) {
        await tasks.save(task(id));
      }
      await contexts.save(contextRecord('home'));
      await contexts.save(contextRecord('work', name: '@work'));
      await clearOutbox();
    });

    Future<void> assign(String taskId, String contextId) => taskContexts.assign(
      taskId: taskId,
      contextId: contextId,
      ownerId: ownerId,
    );

    Future<TaskContextRecord> storedLink() =>
        database.select(database.taskContexts).getSingle();

    test('assigns and finds links in both directions', () async {
      await assign('t1', 'work');
      await assign('t1', 'home');
      await assign('t2', 'home');

      expect(await taskContexts.findContextIdsForTask('t1'), ['home', 'work']);
      expect(await taskContexts.findTaskIdsForContext('home'), ['t1', 't2']);
      expect(await taskContexts.findContextIdsByTask(ownerId), {
        't1': {'home', 'work'},
        't2': {'home'},
      });
      expect(await taskContexts.findContextIdsByTask(otherOwnerId), isEmpty);
      expect(await outbox(), [
        'UPSERT task_context/t1:work',
        'UPSERT task_context/t1:home',
        'UPSERT task_context/t2:home',
      ]);
      final payload = (await changeLog.pending()).first.payload;
      expect(payload, {
        'task_id': 't1',
        'context_id': 'work',
        'owner_id': ownerId,
        'updated_at': now.toIso8601String(),
        'version': 0,
        'deleted': false,
      });
    });

    test('only logs actual changes', () async {
      await assign('t1', 'home');
      await assign('t1', 'home');
      await taskContexts.unassign(taskId: 't1', contextId: 'home');
      await taskContexts.unassign(taskId: 't1', contextId: 'home');
      await taskContexts.unassign(taskId: 't2', contextId: 'home');

      expect(await taskContexts.findContextIdsForTask('t1'), isEmpty);
      expect(await taskContexts.findTaskIdsForContext('home'), isEmpty);
      expect((await storedLink()).deleted, isTrue);
      expect(await outbox(), [
        'UPSERT task_context/t1:home',
        'DELETE task_context/t1:home',
      ]);
      expect((await changeLog.pending()).last.payload['deleted'], true);
    });

    test('revives a deleted link based on its server version', () async {
      await assign('t1', 'home');
      await database
          .update(database.taskContexts)
          .write(const TaskContextsCompanion(version: Value(5)));
      await taskContexts.unassign(taskId: 't1', contextId: 'home');

      await assign('t1', 'home');

      expect((await storedLink()).deleted, isFalse);
      expect(
        [for (final change in await changeLog.pending()) change.baseVersion],
        [0, 5, 5],
      );
    });

    test('a failing outbox write undoes the change', () async {
      await assign('t1', 'home');
      await database.customStatement('DROP TABLE change_log');

      await expectLater(assign('t2', 'home'), throwsA(isA<SqliteException>()));
      await expectLater(
        taskContexts.unassign(taskId: 't1', contextId: 'home'),
        throwsA(isA<SqliteException>()),
      );

      expect(await taskContexts.findTaskIdsForContext('home'), ['t1']);
    });

    test('deleting a task deletes its own links only', () async {
      await assign('t1', 'home');
      await assign('t1', 'work');
      await assign('t2', 'home');
      await clearOutbox();

      await tasks.delete('t1');

      expect(await taskContexts.findContextIdsForTask('t1'), isEmpty);
      expect(await taskContexts.findTaskIdsForContext('home'), ['t2']);
      expect(await contexts.findAll(), hasLength(2));
      expect(await outbox(), [
        'DELETE task_context/t1:home',
        'DELETE task_context/t1:work',
        'DELETE task/t1',
      ]);
    });

    test('a failing task deletion keeps the links', () async {
      await assign('t1', 'home');
      await clearOutbox();
      await database.customStatement(
        'CREATE TRIGGER fail_task BEFORE UPDATE ON task '
        "BEGIN SELECT RAISE(ABORT, 'fail'); END",
      );

      await expectLater(tasks.delete('t1'), throwsA(isA<SqliteException>()));

      expect(await taskContexts.findContextIdsForTask('t1'), ['home']);
      expect(await outbox(), isEmpty);
    });
  });

  test('TimeSpentEntries are filtered by owner, task and day', () async {
    await insertUserAndMission(database);
    await insertOtherUser(database);
    for (final id in ['t1', 't2']) {
      await tasks.save(task(id));
    }
    for (final (id, taskId, day) in [
      ('a', 't1', 28),
      ('b', 't1', 30),
      ('c', 't2', 29),
      ('d', 't1', 31),
    ]) {
      await timeEntries.save(
        timeSpentEntry(id, taskId, date: DateTime.utc(2026, 12, day)),
      );
    }
    await timeEntries.save(timeSpentEntry('e', 't1', owner: otherOwnerId));

    Future<List<String>> ids({
      String? taskId,
      DateTime? from,
      DateTime? to,
    }) async => [
      for (final entry in await timeEntries.findAll(
        filter: TimeSpentEntryRecordFilter(
          ownerId: ownerId,
          taskId: taskId,
          fromDate: from,
          toDate: to,
        ),
      ))
        entry.id,
    ];

    expect(await ids(), ['d', 'b', 'c', 'a']);
    expect(await ids(taskId: 't1'), ['d', 'b', 'a']);
    // Both bounds are inclusive, whatever their time of day.
    expect(
      await ids(from: DateTime(2026, 12, 29, 23), to: DateTime(2026, 12, 30)),
      ['b', 'c'],
    );
    expect(await ids(taskId: 't1', from: DateTime.utc(2026, 12, 30)), [
      'd',
      'b',
    ]);
    expect(await ids(to: DateTime.utc(2026, 12, 27)), isEmpty);
  });

  test('InboxItems are filtered by owner and state, oldest first', () async {
    await insertUser(database);
    await insertOtherUser(database);
    await inboxItems.save(
      inboxItem('a', capturedOn: createdAt.add(const Duration(hours: 1))),
    );
    await inboxItems.save(inboxItem('b'));
    await inboxItems.save(inboxItem('c', processed: true));
    await inboxItems.save(inboxItem('d', owner: otherOwnerId));

    Future<List<String>> ids({required bool unprocessedOnly}) async => [
      for (final item in await inboxItems.findAll(
        filter: InboxItemRecordFilter(
          ownerId: ownerId,
          unprocessedOnly: unprocessedOnly,
        ),
      ))
        item.id,
    ];

    expect(await ids(unprocessedOnly: true), ['b', 'a']);
    expect(await ids(unprocessedOnly: false), ['b', 'c', 'a']);
  });

  test('Contexts are filtered by owner and ordered by name', () async {
    await insertUser(database);
    await insertOtherUser(database);
    await contexts.save(contextRecord('1', name: '@work'));
    await contexts.save(contextRecord('2', name: '@Phone'));
    await contexts.save(contextRecord('3'));
    await contexts.save(contextRecord('4', owner: otherOwnerId));

    expect(
      [for (final c in await contexts.findAll(filter: ownerId)) c.name],
      ['@home', '@Phone', '@work'],
    );
  });

  group('MissionRepository versions', () {
    setUp(() => insertUser(database));

    test('are saved together with the statement', () async {
      await missions.saveWithVersion(missionStatement(), missionVersion('v1'));
      await missions.saveWithVersion(
        missionStatement(currentVersion: 2),
        missionVersion('v2', versionNo: 2, content: 'Second'),
      );

      expect((await missions.findById(missionId))?.currentVersion, 2);
      expect(
        [for (final v in await missions.findVersions(missionId)) v.content],
        ['Live deliberately', 'Second'],
      );
      expect(await outbox(), [
        'UPSERT mission_statement/$missionId',
        'UPSERT mission_statement_version/v1',
        'UPSERT mission_statement/$missionId',
        'UPSERT mission_statement_version/v2',
      ]);
    });

    test('are immutable', () async {
      await missions.saveWithVersion(missionStatement(), missionVersion('v1'));
      await clearOutbox();

      await expectLater(
        missions.saveWithVersion(
          missionStatement(currentVersion: 2),
          missionVersion('v1', versionNo: 2, content: 'Rewritten'),
        ),
        throwsStateError,
      );
      await expectLater(
        missions.saveWithVersion(
          missionStatement(currentVersion: 2),
          missionVersion('v2'),
        ),
        throwsA(isA<SqliteException>()),
      );

      expect((await missions.findById(missionId))?.currentVersion, 1);
      final versions = await missions.findVersions(missionId);
      expect(versions.single.content, 'Live deliberately');
      expect(await outbox(), isEmpty);
    });

    test('are deleted with the statement', () async {
      await missions.saveWithVersion(missionStatement(), missionVersion('v1'));

      await missions.delete(missionId);

      expect(await missions.findAll(), isEmpty);
      expect(await missions.findVersions(missionId), isEmpty);
    });
  });

  group('filters', () {
    setUp(() async {
      await insertUserAndMission(database);
      await focusAreas.save(focusArea('f1'));
    });

    Future<List<String>> taskIds(TaskRecordFilter filter) async => [
      for (final task in await tasks.findAll(filter: filter)) task.id,
    ];

    test('restrict tasks', () async {
      await tasks.save(task('area', focusAreaId: 'f1'));
      await tasks.save(task('archived', status: 'Completed', archived: true));
      await tasks.save(
        task('due', dueDate: DateTime.utc(2026, 12, 31, 8, 0, 0, 0, 500)),
      );
      await database
          .into(database.contexts)
          .insert(
            ContextsCompanion.insert(
              id: 'home',
              ownerId: ownerId,
              name: '@home',
              updatedAt: createdAt,
            ),
          );
      for (final (taskId, deleted) in [('due', false), ('area', true)]) {
        await database
            .into(database.taskContexts)
            .insert(
              TaskContextsCompanion.insert(
                taskId: taskId,
                contextId: 'home',
                ownerId: ownerId,
                updatedAt: createdAt,
                deleted: Value(deleted),
              ),
            );
      }

      expect(await taskIds(const TaskRecordFilter()), [
        'archived',
        'area',
        'due',
      ]);
      expect(await taskIds(const TaskRecordFilter(includeArchived: false)), [
        'area',
        'due',
      ]);
      expect(await taskIds(const TaskRecordFilter(focusAreaId: 'f1')), [
        'area',
      ]);
      expect(await taskIds(const TaskRecordFilter(status: 'Completed')), [
        'archived',
      ]);
      expect(await taskIds(const TaskRecordFilter(contextId: 'home')), ['due']);
      final due = DateTime.utc(2026, 12, 31, 8);
      expect(await taskIds(TaskRecordFilter(dueBefore: due)), isEmpty);
      expect(
        await taskIds(
          TaskRecordFilter(
            dueBefore: due.add(const Duration(seconds: 1)).toLocal(),
          ),
        ),
        ['due'],
      );
    });

    test('restrict the other entities to their parent', () async {
      await tasks.save(task('t1'));
      await tasks.save(task('t2'));
      await subtasks.save(subtask('s2', 't1', position: 1));
      await subtasks.save(subtask('s3', 't1'));
      await subtasks.save(subtask('s1', 't2'));
      await checklistItems.save(checklistItem('c1', 't1', position: 1));
      await checklistItems.save(checklistItem('c2', 't1'));
      await checklistItems.save(checklistItem('c3', 't2'));

      expect(
        [for (final s in await subtasks.findAll(filter: 't1')) s.id],
        ['s3', 's2'],
      );
      expect(
        [for (final c in await checklistItems.findAll(filter: 't1')) c.id],
        ['c2', 'c1'],
      );
      expect(await focusAreas.findAll(filter: missionId), hasLength(1));
      expect(await focusAreas.findAll(filter: 'other'), isEmpty);
      expect(await missions.findAll(filter: ownerId), hasLength(1));
      expect(await missions.findAll(filter: 'other'), isEmpty);
    });
  });
}
