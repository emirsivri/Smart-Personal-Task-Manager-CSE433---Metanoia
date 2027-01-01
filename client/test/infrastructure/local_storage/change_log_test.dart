import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

void main() {
  late LocalDatabase database;
  late ChangeLog changeLog;

  setUp(() {
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
  });

  tearDown(() => database.close());

  ChangeLogEntry entry(String changeId, {String tableName = 'task'}) =>
      ChangeLogEntry(
        changeId: changeId,
        tableName: tableName,
        recordId: 'record-$changeId',
        operation: ChangeOperation.upsert,
        payload: {'id': 'record-$changeId', 'done': true, 'location': null},
        baseVersion: 3,
        createdAt: createdAt,
      );

  Future<List<String>> pendingIds() async => [
    for (final change in await changeLog.pending()) change.changeId,
  ];

  test('returns recorded changes unaltered and in order', () async {
    for (final id in ['c', 'a', 'b']) {
      await changeLog.record(entry(id));
    }

    expect(await pendingIds(), ['c', 'a', 'b']);
    final first = (await changeLog.pending()).first;
    expect(first.tableName, 'task');
    expect(first.recordId, 'record-c');
    expect(first.operation, ChangeOperation.upsert);
    expect(first.payload, {'id': 'record-c', 'done': true, 'location': null});
    expect(first.baseVersion, 3);
    expect(first.createdAt, createdAt);
  });

  test('markSent removes only the accepted changes', () async {
    for (final id in ['a', 'b', 'c']) {
      await changeLog.record(entry(id));
    }

    await changeLog.markSent(['b', 'unknown']);

    expect(await pendingIds(), ['a', 'c']);
  });

  test('rebase updates the base version and keeps the order', () async {
    for (final id in ['a', 'b', 'c']) {
      await changeLog.record(entry(id));
    }

    await changeLog.rebase(['c', 'a'], 9);

    expect(await pendingIds(), ['a', 'b', 'c']);
    expect(
      [for (final change in await changeLog.pending()) change.baseVersion],
      [9, 3, 9],
    );
  });

  test('refuses device-local data', () async {
    await expectLater(
      changeLog.record(entry('a', tableName: 'appointment')),
      throwsArgumentError,
    );
    expect(await pendingIds(), isEmpty);
  });
}
