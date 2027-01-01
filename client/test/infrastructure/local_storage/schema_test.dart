import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../support/records.dart';

void main() {
  late LocalDatabase database;

  setUp(() async {
    database = LocalDatabase.inMemory();
    await insertUserAndMission(database);
  });

  tearDown(() => database.close());

  Matcher violates(String constraint) => throwsA(
    isA<SqliteException>().having(
      (error) => error.message,
      'message',
      contains('$constraint constraint failed'),
    ),
  );

  Future<void> insertTask(TaskRecord record) =>
      database.into(database.tasks).insert(record);

  test('creates every specified table', () async {
    final rows = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();

    expect(rows.map((row) => row.read<String>('name')), {
      ...LocalDatabase.synchronizedTables,
      'appointment',
      'change_log',
      'sync_state',
    });
  });

  group('task linkage', () {
    setUp(() => database.into(database.focusAreas).insert(focusArea('f1')));

    test('accepts a Mission Statement only', () => insertTask(task('t1')));

    test(
      'accepts a Focus Area only',
      () => insertTask(task('t1', focusAreaId: 'f1')),
    );

    test('rejects neither', () async {
      final unlinked = task('t1')
          .copyWith(missionStatementId: const Value(null));
      await expectLater(insertTask(unlinked), violates('CHECK'));
    });

    test('rejects both', () async {
      final both = task('t1').copyWith(focusAreaId: const Value('f1'));
      await expectLater(insertTask(both), violates('CHECK'));
    });
  });

  group('task archiving', () {
    test(
      'accepts Completed',
      () => insertTask(task('t1', status: 'Completed', archived: true)),
    );

    for (final status in ['NotStarted', 'InProgress', 'Deferred']) {
      test('rejects $status', () async {
        await expectLater(
          insertTask(task('t1', status: status, archived: true)),
          violates('CHECK'),
        );
      });
    }
  });

  test('task rejects an empty title and unknown enum values', () async {
    for (final invalid in [
      task('t1', title: ''),
      task('t1', status: 'Archived'),
      task('t1').copyWith(priority: 'Urgent'),
      task('t1').copyWith(quadrant: const Value('Q5')),
    ]) {
      await expectLater(insertTask(invalid), violates('CHECK'));
    }
  });

  test('time_spent_entry requires a positive duration', () async {
    await insertTask(task('t1'));
    Future<void> insertEntry(int minutes) => database
        .into(database.timeSpentEntries)
        .insert(
          TimeSpentEntriesCompanion.insert(
            id: 'e$minutes',
            ownerId: ownerId,
            taskId: 't1',
            date: DateTime(2026, 12, 31, 23, 30),
            durationMinutes: minutes,
            updatedAt: createdAt,
          ),
        );

    await expectLater(insertEntry(0), violates('CHECK'));
    await expectLater(insertEntry(-5), violates('CHECK'));

    await insertEntry(1);
    final stored = await database.select(database.timeSpentEntries).getSingle();
    expect(stored.date, DateTime.utc(2026, 12, 31));
  });

  test('mission_statement_version rejects a duplicate number', () async {
    final versions = database.into(database.missionStatementVersions);
    await versions.insert(missionVersion('v1'));

    await expectLater(
      versions.insert(missionVersion('v2')),
      violates('UNIQUE'),
    );
    await versions.insert(missionVersion('v2', versionNo: 2));
  });

  test('mission_statement shares its id with its owner', () async {
    await expectLater(
      database
          .into(database.missionStatements)
          .insert(missionStatement().copyWith(id: 'other')),
      violates('CHECK'),
    );
  });

  test('focus_area cannot be purged while a task refers to it', () async {
    await database.into(database.focusAreas).insert(focusArea('f1'));
    await insertTask(task('t1', focusAreaId: 'f1'));

    await expectLater(
      database.delete(database.focusAreas).go(),
      violates('FOREIGN KEY'),
    );

    await database.delete(database.tasks).go();
    expect(await database.delete(database.focusAreas).go(), 1);
  });

  test('purging a task cascades to everything that belongs to it', () async {
    await insertTask(task('t1'));
    await database.into(database.subtasks).insert(subtask('s1', 't1'));
    await database
        .into(database.checklistItems)
        .insert(checklistItem('c1', 't1'));
    await database
        .into(database.timeSpentEntries)
        .insert(
          TimeSpentEntriesCompanion.insert(
            id: 'e1',
            ownerId: ownerId,
            taskId: 't1',
            date: createdAt,
            durationMinutes: 5,
            updatedAt: createdAt,
          ),
        );
    Future<void> insertDeadline(String id) => database
        .into(database.deadlineRepresentations)
        .insert(
          DeadlineRepresentationsCompanion.insert(
            id: id,
            ownerId: ownerId,
            taskId: 't1',
            dueDateTime: createdAt,
            externalId: 'external',
            lastSynchronized: createdAt,
            updatedAt: createdAt,
          ),
        );
    await insertDeadline('d1');
    await expectLater(insertDeadline('d2'), violates('UNIQUE'));

    await database.delete(database.tasks).go();

    expect(await database.select(database.subtasks).get(), isEmpty);
    expect(await database.select(database.checklistItems).get(), isEmpty);
    expect(await database.select(database.timeSpentEntries).get(), isEmpty);
    expect(
      await database.select(database.deadlineRepresentations).get(),
      isEmpty,
    );
  });

  test('sync_state holds only the row with id 1', () async {
    final initial = await database.select(database.syncStates).getSingle();
    expect(initial.id, 1);
    expect(initial.lastServerVersion, 0);
    expect(initial.lastSyncAt, isNull);

    await expectLater(
      database
          .into(database.syncStates)
          .insert(const SyncStatesCompanion(id: Value(2))),
      violates('CHECK'),
    );
  });

  group('applyRemote', () {
    RemoteChange remote(
      String tableName,
      Map<String, dynamic> payload, {
      int version = 7,
      bool deleted = false,
    }) => RemoteChange(
      tableName: tableName,
      version: version,
      deleted: deleted,
      updatedAt: createdAt,
      payload: payload,
    );

    Future<void> apply(List<RemoteChange> changes) =>
        database.applyRemote(changes, serverVersion: 7, syncedAt: createdAt);

    test('stores rows in any order without touching the outbox', () async {
      await insertTask(task('t1', dueDate: createdAt));

      await apply([
        remote('subtask', subtask('s1', 't2').toJson()),
        remote('task', task('t2').toJson()),
        remote('task', task('t1').toJson(), deleted: true),
      ]);

      final tasks = {
        for (final row in await database.select(database.tasks).get())
          row.id: row,
      };
      expect(tasks['t2']!.version, 7);
      expect(tasks['t1']!.deleted, isTrue);
      expect(tasks['t1']!.dueDate, isNull);
      expect(await database.select(database.subtasks).get(), hasLength(1));
      expect(await ChangeLog(database).pending(), isEmpty);

      final state = await database.select(database.syncStates).getSingle();
      expect(state.lastServerVersion, 7);
      expect(state.lastSyncAt, createdAt);
    });

    test('is atomic and refuses device-local tables', () async {
      await expectLater(
        apply([
          remote('task', task('t1').toJson()),
          remote('appointment', const {}),
        ]),
        throwsArgumentError,
      );

      expect(await database.select(database.tasks).get(), isEmpty);
      final state = await database.select(database.syncStates).getSingle();
      expect(state.lastServerVersion, 0);
    });
  });
}
