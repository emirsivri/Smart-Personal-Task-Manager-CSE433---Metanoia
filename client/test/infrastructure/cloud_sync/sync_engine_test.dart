import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/fake_sync_server.dart';
import '../../support/in_memory_secure_key_store.dart';
import '../../support/records.dart';

/// One device of the user.
class _Device implements SyncListener {
  _Device._(this.keyStore, FakeSyncServer server)
    : api = ApiClient(keyStore: keyStore, httpClient: server.client);

  static Future<_Device> create(FakeSyncServer server) async {
    final device = _Device._(await signedInKeyStore(server), server);
    await insertUser(device.database);
    device.engine.subscribe(device);
    return device;
  }

  final InMemorySecureKeyStore keyStore;
  final ApiClient api;
  final database = LocalDatabase.inMemory();
  final connectivity = DefaultConnectivityMonitor();
  late final changeLog = ChangeLog(database);
  late final engine = SyncEngine(
    database: database,
    changeLog: changeLog,
    api: api,
    connectivity: connectivity,
  );
  DateTime now = createdAt;
  late final tasks = TaskRepository(database, changeLog, clock: () => now);
  late final missions = MissionRepository(
    database,
    changeLog,
    clock: () => now,
  );
  late final contexts = ContextRepository(
    database,
    changeLog,
    clock: () => now,
  );
  late final links = TaskContextRepository(
    database,
    changeLog,
    clock: () => now,
  );
  final results = <SyncResult>[];
  final states = <SyncState>[];

  @override
  void onSyncCompleted(SyncResult result) => results.add(result);

  @override
  void onSyncStatusChanged(SyncStatus status) => states.add(status.state);

  /// Writes a Mission Statement version as `MissionManager` does.
  Future<void> writeMission(String id, int versionNo, DateTime at) async {
    now = at;
    final existing = await missions.findById(missionId);
    await missions.saveWithVersion(
      (existing ?? missionStatement()).copyWith(
        currentVersion: versionNo,
        lastUpdated: at,
      ),
      missionVersion(
        id,
        versionNo: versionNo,
        content: 'Text of $id',
      ).copyWith(createdAt: at),
    );
  }

  Future<String> titleOf(String taskId) async =>
      (await tasks.findById(taskId))!.title;

  Future<void> rename(String taskId, String title, DateTime at) async {
    now = at;
    final record = await tasks.findById(taskId);
    await tasks.save(record!.copyWith(title: title));
  }

  Future<void> assign(String taskId, String contextId) =>
      links.assign(taskId: taskId, contextId: contextId, ownerId: ownerId);

  Future<void> close() async {
    engine.dispose();
    await database.close();
  }
}

void main() {
  // Each device has its own database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakeSyncServer server;
  late _Device device;

  DateTime minutes(int count) => createdAt.add(Duration(minutes: count));

  Future<_Device> addDevice() async {
    final added = await _Device.create(server);
    addTearDown(added.close);
    return added;
  }

  setUp(() async {
    server = FakeSyncServer();
    device = await addDevice();
  });

  /// Two devices that both know the Mission Statement and the task `t1`.
  Future<_Device> shareTask() async {
    await device.writeMission('v1', 1, createdAt);
    await device.tasks.save(task('t1'));
    await device.engine.syncNow();
    final other = await addDevice();
    await other.engine.syncNow();
    return other;
  }

  test('pushes the outbox and pulls the changes of other devices', () async {
    final other = await shareTask();

    expect(await other.titleOf('t1'), 'Write report');
    expect(await device.changeLog.pending(), isEmpty);
    final state = await device.database.getSyncState();
    expect(state.lastServerVersion, server.version);
    expect(device.engine.status.state, SyncState.idle);
    expect(device.engine.status.lastSyncAt, isNotNull);
    expect(device.engine.status.pendingCount, 0);
    expect(device.results.single.isSuccessful, isTrue);
    expect(device.results.single.sentCount, 3);

    final push = server.requestsTo('/sync/push').first;
    final body = jsonDecode(push.body) as Map<String, dynamic>;
    final change = (body['changes'] as List).last as Map;
    expect(change.keys, {
      'changeId',
      'tableName',
      'recordId',
      'operation',
      'baseVersion',
      'updatedAt',
      'payload',
    });

    await device.engine.syncNow();
    // An empty outbox is not sent, and only newer changes are requested.
    expect(server.requestsTo('/sync/push'), hasLength(1));
    expect(
      server.requests.last.url.queryParameters['since'],
      '${server.version}',
    );
  });

  test('counts unsent changes while they are made', () async {
    await device.writeMission('v1', 1, createdAt);
    await pumpEventQueue();

    expect(device.engine.status.pendingCount, 2);
  });

  test('runs once at a time and combines calls during a run', () async {
    final answer = Completer<void>();
    server.intercept = (_) async {
      await answer.future;
      return null;
    };

    final first = device.engine.syncNow();
    final second = device.engine.syncNow();
    final third = device.engine.syncNow();
    await pumpEventQueue();
    expect(server.requests, hasLength(1));
    expect(identical(second, third), isTrue);
    answer.complete();
    await Future.wait([first, second, third]);

    expect(server.requests, hasLength(2));
  });

  test('renews an expired access token and repeats the run', () async {
    await device.writeMission('v1', 1, createdAt);
    server.accessToken = 'access-5';

    final result = await device.engine.syncNow();

    expect(result.isSuccessful, isTrue);
    expect(server.paths, [
      '/sync/push',
      '/auth/refresh',
      '/sync/push',
      '/sync/pull',
    ]);
    expect(await device.changeLog.pending(), isEmpty);
  });

  test('keeps all data when the session has expired', () async {
    await device.writeMission('v1', 1, createdAt);
    server
      ..accessToken = 'access-5'
      ..refreshToken = 'revoked';

    final result = await device.engine.syncNow();

    expect(result.state, SyncState.sessionExpired);
    expect(device.engine.status.state, SyncState.sessionExpired);
    expect(device.engine.status.lastError, contains('sign in again'));
    expect(await device.changeLog.pending(), hasLength(2));
    expect(await device.missions.findById(missionId), isNotNull);
    expect(await device.api.hasTokens(), isFalse);
  });

  for (final (name, respond, state) in [
    (
      'a lost connection',
      (_) => throw const SocketException('offline'),
      SyncState.offline,
    ),
    ('an error of the server', (_) => http.Response('', 503), SyncState.error),
    (
      'a rejected change',
      (_) => FakeSyncServer.error(400, 'INVALID_REQUEST', 'No such column'),
      SyncState.error,
    ),
  ]) {
    test('$name keeps the outbox and is shown', () async {
      await device.writeMission('v1', 1, createdAt);
      server.intercept = respond;

      final result = await device.engine.syncNow();

      expect(result.state, state);
      expect(device.engine.status.state, state);
      expect(device.engine.status.lastError, isNotNull);
      expect(device.engine.status.pendingCount, 2);
      expect((await device.database.getSyncState()).lastSyncAt, isNull);

      server.intercept = null;
      await device.engine.syncNow();
      expect(device.engine.status.state, SyncState.idle);
      expect(device.engine.status.lastError, isNull);
      expect(device.engine.status.pendingCount, 0);
    });
  }

  test('sends nothing while the device is offline', () async {
    device.connectivity.setOnline(false);

    expect((await device.engine.syncNow()).state, SyncState.offline);
    expect(server.requests, isEmpty);
  });

  test('a run does not change the data after the engine stopped', () async {
    server.put(
      'inbox_item',
      'i1',
      inboxItem('i1').toJson(),
      updatedAt: createdAt,
    );
    final answer = Completer<void>();
    server.intercept = (_) async {
      await answer.future;
      return null;
    };

    final run = device.engine.syncNow();
    await pumpEventQueue();
    device.engine.stop();
    answer.complete();
    await run;

    final items = device.database.select(device.database.inboxItems);
    expect(await items.get(), isEmpty);
    expect(device.results, isEmpty);
  });

  group('triggers', () {
    // testWidgets, because it controls the time.
    testWidgets('a start, every 15 minutes and a restored connection', (
      tester,
    ) async {
      int pulls() => server.requestsTo('/sync/pull').length;
      device.engine.start();
      await tester.pump();
      expect(pulls(), 1);

      await tester.pump(const Duration(minutes: 15));
      await tester.pump();
      expect(pulls(), 2);

      device.connectivity.setOnline(false);
      await tester.pump();
      expect(device.engine.status.state, SyncState.offline);
      device.connectivity.setOnline(true);
      await tester.pump();
      expect(pulls(), 3);

      device.engine.stop();
      await tester.pump(const Duration(hours: 1));
      expect(pulls(), 3);
    });

    testWidgets('a failure is retried later and later', (tester) async {
      server.intercept = (_) => http.Response('', 500);
      device.engine.start();
      await tester.pump();
      expect(server.requests, hasLength(1));

      await tester.pump(const Duration(seconds: 30));
      expect(server.requests, hasLength(2));
      await tester.pump(const Duration(seconds: 59));
      expect(server.requests, hasLength(2));
      await tester.pump(const Duration(seconds: 1));
      expect(server.requests, hasLength(3));

      server.intercept = null;
      await tester.pump(const Duration(minutes: 2));
      expect(device.engine.status.state, SyncState.idle);
      device.engine.stop();
    });
  });

  group('conflicts', () {
    test('a later change of another device wins and is announced', () async {
      final other = await shareTask();
      await device.rename('t1', 'Earlier', minutes(1));
      await other.rename('t1', 'Later', minutes(2));
      await other.engine.syncNow();

      await device.engine.syncNow();

      expect(await device.titleOf('t1'), 'Later');
      expect(await device.changeLog.pending(), isEmpty);
      final notice = device.engine.status.conflictNotices.single;
      expect(notice.tableName, 'task');
      expect(notice.label, 'Earlier');
      expect(notice.remoteUpdatedAt, minutes(2));

      device.engine.dismissConflictNotices();
      expect(device.engine.status.conflictNotices, isEmpty);
    });

    test('a later local change is pushed again', () async {
      final other = await shareTask();
      await other.rename('t1', 'Earlier', minutes(1));
      await other.engine.syncNow();
      await device.rename('t1', 'Draft', minutes(2));
      await device.rename('t1', 'Later', minutes(3));

      await device.engine.syncNow();
      await other.engine.syncNow();

      expect(await device.titleOf('t1'), 'Later');
      expect(await other.titleOf('t1'), 'Later');
      expect(await device.changeLog.pending(), isEmpty);
      expect(device.engine.status.conflictNotices, isEmpty);
    });

    test('does not push forever if the server never accepts', () async {
      await shareTask();
      await device.rename('t1', 'Mine', minutes(5));
      server.requests.clear();
      server.intercept = (request) {
        // Another device is always faster.
        if (request.url.path == '/sync/push') {
          server.put(
            'task',
            't1',
            task('t1', title: 'Theirs').toJson(),
            updatedAt: minutes(1),
          );
        }
        return null;
      };

      await device.engine.syncNow();

      expect(server.requestsTo('/sync/push'), hasLength(3));
      expect(await device.titleOf('t1'), 'Mine');
      expect(device.engine.status.pendingCount, 1);
    });

    test('an edit during the pull is not overwritten', () async {
      final other = await shareTask();
      await other.rename('t1', 'Earlier', minutes(1));
      await other.engine.syncNow();
      server.intercept = (request) async {
        if (request.url.path == '/sync/pull') {
          server.intercept = null;
          await device.rename('t1', 'Just now', minutes(2));
        }
        return null;
      };

      await device.engine.syncNow();
      await other.engine.syncNow();

      expect(await device.titleOf('t1'), 'Just now');
      expect(await other.titleOf('t1'), 'Just now');
    });
  });

  test('keeps Mission Statement versions that were written offline on two '
      'devices', () async {
    final other = await shareTask();
    await device.writeMission('v2a', 2, minutes(2));
    await other.writeMission('v2b', 2, minutes(1));

    await device.engine.syncNow();
    await other.engine.syncNow();
    await device.engine.syncNow();

    for (final each in [device, other]) {
      final versions = await each.missions.findVersions(missionId);
      expect(
        {for (final version in versions) version.id: version.versionNo},
        {'v1': 1, 'v2a': 2, 'v2b': 3},
      );
      // The one that was written last, not the one that was synchronized last.
      final statement = await each.missions.findById(missionId);
      expect(statement!.currentVersion, 2);
      expect(each.engine.status.state, SyncState.idle);
      expect(each.engine.status.conflictNotices, isEmpty);
    }
  });

  test('merges Contexts with the same name of two devices', () async {
    final other = await shareTask();
    await device.contexts.save(contextRecord('c1', name: '@Home'));
    await device.assign('t1', 'c1');
    await other.tasks.save(task('t2'));
    await other.contexts.save(contextRecord('c2', name: '@home'));
    await other.assign('t1', 'c2');
    await other.assign('t2', 'c2');

    await device.engine.syncNow();
    await other.engine.syncNow();
    await device.engine.syncNow();

    for (final each in [device, other]) {
      final contexts = await each.contexts.findAll(filter: ownerId);
      expect(contexts.single.id, 'c1');
      final links = await each.database
          .select(each.database.taskContexts)
          .get();
      expect(
        {
          for (final link in links)
            if (!link.deleted) (link.taskId, link.contextId),
        },
        {('t1', 'c1'), ('t2', 'c1')},
      );
      expect(await each.changeLog.pending(), isEmpty);
    }
  });
}
