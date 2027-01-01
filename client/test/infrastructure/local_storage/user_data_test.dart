import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart' as records;

void main() {
  const accountId = '00000000-0000-4000-8000-0000000000aa';
  late LocalDatabase database;
  late ChangeLog changeLog;

  setUp(() {
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
  });
  tearDown(() => database.close());

  Future<void> migrate({String id = accountId}) => migrateLocalUserToAccount(
    database,
    id: id,
    name: 'Grace',
    email: 'grace@example.com',
    authProvider: 'LOCAL',
  );

  Future<void> insertAppointment(String owner) => database.customStatement(
    'INSERT INTO appointment '
    '(id, owner_id, title, "start", "end", updated_at) '
    "VALUES ('a1', ?, 'Dentist', ?, ?, ?)",
    [
      owner,
      '2026-12-01T09:00:00.000Z',
      '2026-12-01T10:00:00.000Z',
      '2026-12-01T09:00:00.000Z',
    ],
  );

  /// Returns the values of [column] in all rows of [table].
  Future<Set<Object?>> valuesOf(String table, String column) async => {
    for (final row
        in await database.customSelect('SELECT $column FROM $table').get())
      row.data[column],
  };

  /// Creates data as an offline user. Returns their id.
  Future<String> workOffline() async {
    final id = await ensureLocalUser(database);
    await MissionRepository(database, changeLog).saveWithVersion(
      records.missionStatement().copyWith(id: id, ownerId: id),
      records
          .missionVersion('v1')
          .copyWith(ownerId: id, missionStatementId: id),
    );
    await FocusAreaRepository(database, changeLog).save(
      records.focusArea('f1').copyWith(ownerId: id, missionStatementId: id),
    );
    final tasks = TaskRepository(database, changeLog);
    await tasks.save(
      records.task('t1', focusAreaId: 'f1').copyWith(ownerId: id),
    );
    await InboxItemRepository(
      database,
      changeLog,
    ).save(records.inboxItem('i1', owner: id));
    await insertAppointment(id);
    return id;
  }

  group('migrateLocalUserToAccount', () {
    test('replaces an unused placeholder', () async {
      await ensureLocalUser(database);

      await migrate();

      final user = await database.select(database.userAccounts).getSingle();
      expect((user.id, user.name), (accountId, 'Grace'));
      expect(await changeLog.pending(), isEmpty);
    });

    test('hands over all offline data and its unsent changes', () async {
      final localId = await workOffline();
      final before = await changeLog.pending();

      await migrate();

      expect(await valuesOf('user_account', 'id'), {accountId});
      expect(await valuesOf('mission_statement', 'id'), {accountId});
      for (final table in [
        'mission_statement',
        'mission_statement_version',
        'focus_area',
        'task',
        'inbox_item',
        'appointment',
      ]) {
        expect(await valuesOf(table, 'owner_id'), {accountId}, reason: table);
      }
      expect(await valuesOf('focus_area', 'mission_statement_id'), {accountId});
      final after = await changeLog.pending();
      expect(after, hasLength(before.length));
      for (final change in after) {
        expect(change.recordId, isNot(localId));
        expect(change.payload.values, isNot(contains(localId)));
        expect(change.payload['owner_id'], accountId);
      }
      expect(
        after.firstWhere((c) => c.tableName == 'mission_statement').recordId,
        accountId,
      );
      final violations = await database
          .customSelect('PRAGMA foreign_key_check')
          .get();
      expect(violations, isEmpty);
    });

    test('pushes Weekly Review settings that were made offline', () async {
      final id = await ensureLocalUser(database);
      await UserAccountRepository(
        database,
        changeLog,
      ).updateWeeklyReview(id, weeklyReviewDay: 'Friday');

      await migrate();

      final change = (await changeLog.pending()).single;
      expect(change.recordId, accountId);
      expect(change.payload['weekly_review_day'], 'Friday');
    });

    test('keeps the data of the same account', () async {
      await records.insertUserAndMission(database);

      await migrate(id: records.ownerId);

      final user = await database.select(database.userAccounts).getSingle();
      expect((user.id, user.name), (records.ownerId, 'Grace'));
      expect(await valuesOf('mission_statement', 'id'), {records.ownerId});
    });

    test('refuses to mix the data of two accounts', () async {
      await records.insertUserAndMission(database);

      await expectLater(migrate(), throwsStateError);

      expect(await valuesOf('user_account', 'id'), {records.ownerId});
    });
  });

  test('wipeUserData deletes everything and starts over', () async {
    await workOffline();
    await migrate();
    await database.applyRemote(
      const [],
      serverVersion: 9,
      syncedAt: records.createdAt,
    );

    await wipeUserData(database);

    for (final table in [
      ...LocalDatabase.synchronizedTables,
      'appointment',
      'change_log',
    ]) {
      final rows = await database.customSelect('SELECT * FROM $table').get();
      expect(rows, isEmpty, reason: table);
    }
    final state = await database.getSyncState();
    expect((state.lastServerVersion, state.lastSyncAt), (0, null));
    // The app can be used again.
    await workOffline();
  });

  group('a snapshot', () {
    RemoteChange remote(String tableName, Map<String, dynamic> payload) =>
        RemoteChange(
          tableName: tableName,
          version: 7,
          deleted: false,
          updatedAt: records.createdAt,
          payload: payload,
        );

    test('replaces the synchronized data only', () async {
      await records.insertUserAndMission(database);
      for (final id in ['old', 'kept']) {
        await database
            .into(database.inboxItems)
            .insert(records.inboxItem(id).copyWith(version: 3));
      }
      await database
          .into(database.focusAreas)
          .insert(records.focusArea('gone').copyWith(version: 3));
      await database
          .into(database.tasks)
          .insert(records.task('t1', focusAreaId: 'gone', version: 3));
      await InboxItemRepository(
        database,
        changeLog,
      ).save(records.inboxItem('unsent'));
      await insertAppointment(records.ownerId);

      await database.applyRemote(
        [
          remote('mission_statement', records.missionStatement().toJson()),
          remote('inbox_item', records.inboxItem('kept').toJson()),
          remote('inbox_item', records.inboxItem('new').toJson()),
        ],
        serverVersion: 7,
        syncedAt: records.createdAt,
        isSnapshot: true,
      );

      expect(await valuesOf('inbox_item', 'id'), {'kept', 'new', 'unsent'});
      expect(await valuesOf('task', 'id'), isEmpty);
      expect(await valuesOf('focus_area', 'id'), isEmpty);
      expect(await valuesOf('appointment', 'id'), {'a1'});
      expect(await valuesOf('user_account', 'id'), {records.ownerId});
      expect((await changeLog.pending()).single.recordId, 'unsent');
    });

    test('reports unsent changes that it makes impossible', () async {
      await records.insertUserAndMission(database);
      await database
          .into(database.tasks)
          .insert(records.task('t1', version: 3));
      await SubtaskRepository(
        database,
        changeLog,
      ).save(records.subtask('s1', 't1'));

      final applied = await database.applyRemote(
        [remote('mission_statement', records.missionStatement().toJson())],
        serverVersion: 7,
        syncedAt: records.createdAt,
        isSnapshot: true,
      );

      expect(applied.discarded.single.local.recordId, 's1');
      expect(await valuesOf('subtask', 'id'), isEmpty);
      expect(await changeLog.pending(), isEmpty);
    });
  });
}
