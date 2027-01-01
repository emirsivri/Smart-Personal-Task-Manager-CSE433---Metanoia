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

  setUp(() {
    DateTime clock() => now;
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    missions = MissionRepository(database, changeLog, clock: clock);
    focusAreas = FocusAreaRepository(database, changeLog, clock: clock);
    tasks = TaskRepository(database, changeLog, clock: clock);
    subtasks = SubtaskRepository(database, changeLog, clock: clock);
    checklistItems = ChecklistItemRepository(database, changeLog, clock: clock);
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
      await clearOutbox();
      await database.customStatement(
        'CREATE TRIGGER fail_task BEFORE UPDATE ON task '
        "BEGIN SELECT RAISE(ABORT, 'fail'); END",
      );

      await expectLater(tasks.delete('t1'), throwsA(isA<SqliteException>()));

      expect(await tasks.findById('t1'), isNotNull);
      expect(await subtasks.findById('s1'), isNotNull);
      expect(await outbox(), isEmpty);
    });
  });

  test('deleting a task deletes its own children only', () async {
    await insertUserAndMission(database);
    for (final id in ['1', '2']) {
      await tasks.save(task('t$id'));
      await subtasks.save(subtask('s$id', 't$id'));
      await checklistItems.save(checklistItem('c$id', 't$id'));
    }
    await clearOutbox();

    await tasks.delete('t1');

    expect((await tasks.findAll()).single.id, 't2');
    expect((await subtasks.findAll()).single.id, 's2');
    expect((await checklistItems.findAll()).single.id, 'c2');
    expect(await outbox(), [
      'DELETE subtask/s1',
      'DELETE checklist_item/c1',
      'DELETE task/t1',
    ]);
    final child = await subtasks.findById('s1', includeDeleted: true);
    expect(child?.updatedAt, now);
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
