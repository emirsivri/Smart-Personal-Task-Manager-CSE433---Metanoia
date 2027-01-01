import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/fake_sync_server.dart';
import '../../support/in_memory_secure_key_store.dart';
import '../../support/records.dart' as records;

class _Listener implements AuthChangedListener {
  final results = <SyncResult>[];
  var changes = 0;

  @override
  void onAuthChanged() => changes++;

  @override
  void onSyncCompleted(SyncResult result) => results.add(result);
}

void main() {
  late FakeSyncServer server;
  late LocalDatabase database;
  late ChangeLog changeLog;
  late InMemorySecureKeyStore keyStore;
  late ApiClient api;
  late SyncEngine engine;
  late AuthService auth;

  /// What starting the app does.
  Future<void> start({GoogleIdTokenProvider? googleIdTokens}) async {
    api = ApiClient(keyStore: keyStore, httpClient: server.client);
    engine = SyncEngine(
      database: database,
      changeLog: changeLog,
      api: api,
      connectivity: DefaultConnectivityMonitor(),
    );
    auth = AuthService(
      accounts: UserAccountRepository(database, changeLog),
      changeLog: changeLog,
      api: api,
      sync: engine,
      googleIdTokens: googleIdTokens,
    );
    await auth.restoreSession();
  }

  void stop() {
    auth.dispose();
    engine.dispose();
  }

  Future<void> restart() {
    stop();
    return start();
  }

  Future<void> capture(String id) => InboxItemRepository(
    database,
    changeLog,
  ).save(records.inboxItem(id, owner: auth.ownerId));

  Future<List<InboxItemRecord>> inboxItems() =>
      database.select(database.inboxItems).get();

  Map<String, dynamic> bodyOf(String path) =>
      jsonDecode(server.requestsTo(path).last.body) as Map<String, dynamic>;

  void goOffline() =>
      server.intercept = (_) => throw const SocketException('offline');

  setUp(() async {
    server = FakeSyncServer();
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    keyStore = InMemorySecureKeyStore();
    await start();
  });

  tearDown(() async {
    stop();
    await database.close();
  });

  test('starts signed out', () async {
    expect(auth.lifecycleState, ClientLifecycleState.signedOut);
    expect(auth.isAuthenticated(), isFalse);
    expect(await auth.getCurrentUser(), isNull);
    expect(await auth.getSession(), isNull);
    await expectLater(auth.requestSync(), throwsA(isA<NotSignedInException>()));
  });

  test('registers and signs in', () async {
    final listener = _Listener();
    auth.subscribe(listener);

    final user = await auth.register(
      ' Ada ',
      ' ada@example.com ',
      'longenough',
    );

    expect((user.id, user.email), (records.ownerId, 'ada@example.com'));
    expect(user.weeklyReviewDay, DayOfWeek.sunday);
    expect(bodyOf('/auth/register'), {
      'name': 'Ada',
      'email': 'ada@example.com',
      'password': 'longenough',
    });
    expect(auth.isAuthenticated(), isTrue);
    expect(auth.ownerId, records.ownerId);
    expect((await auth.getCurrentUser())!.name, 'Ada');
    expect(await keyStore.get(ApiClient.refreshTokenName), 'refresh-0');
    expect(listener.changes, greaterThan(0));
  });

  test('checks the input before sending it', () async {
    await expectLater(
      auth.register(' ', 'ada', 'short'),
      throwsA(
        isA<AuthValidationException>().having(
          (e) => e.errors.keys,
          'fields',
          AuthField.values,
        ),
      ),
    );
    await expectLater(
      auth.logIn('ada@example.com', ''),
      throwsA(
        isA<AuthValidationException>().having((e) => e.errors.keys, 'fields', [
          AuthField.password,
        ]),
      ),
    );
    expect(server.requests, isEmpty);
  });

  for (final (status, code, matcher) in [
    (401, 'INVALID_CREDENTIALS', isA<InvalidCredentialsException>()),
    (409, 'EMAIL_ALREADY_IN_USE', isA<EmailAlreadyInUseException>()),
    (423, 'ACCOUNT_LOCKED', isA<AccountLockedException>()),
    (
      503,
      'GOOGLE_SIGN_IN_NOT_CONFIGURED',
      isA<GoogleSignInUnavailableException>(),
    ),
    (500, 'INTERNAL_SERVER_ERROR', isA<AuthServerException>()),
  ]) {
    test('explains the error $code', () async {
      server.intercept = (_) => FakeSyncServer.error(status, code, 'Nope');

      await expectLater(
        auth.logIn('ada@example.com', 'longenough'),
        throwsA(matcher),
      );
      expect(auth.isAuthenticated(), isFalse);
      expect(await api.hasTokens(), isFalse);
    });
  }

  test('explains that the server is unreachable', () async {
    goOffline();

    await expectLater(
      auth.logIn('ada@example.com', 'longenough'),
      throwsA(isA<AuthServerUnreachableException>()),
    );
  });

  test('takes over and pushes what was created offline', () async {
    await auth.continueOffline();
    expect(auth.lifecycleState, ClientLifecycleState.localOnly);
    await capture('i1');
    await auth.logOut();
    expect(await inboxItems(), hasLength(1));

    await auth.logIn('ada@example.com', 'longenough');
    await auth.requestSync();

    expect((await inboxItems()).single.ownerId, records.ownerId);
    expect(server.stored.keys, [('inbox_item', 'i1')]);
    expect(auth.getSyncStatus().pendingCount, 0);
    expect(auth.getSyncStatus().lastSyncAt, isNotNull);
  });

  test('pulls the data of the account and tells the views', () async {
    server.put(
      'inbox_item',
      'i9',
      records.inboxItem('i9').toJson(),
      updatedAt: records.createdAt,
    );
    final listener = _Listener();
    auth.subscribe(listener);

    await auth.logIn('ada@example.com', 'longenough');
    await pumpEventQueue();

    expect((await inboxItems()).single.id, 'i9');
    expect(listener.results.first.receivedCount, 1);
  });

  test('stays signed in after a restart, also offline', () async {
    await auth.logIn('ada@example.com', 'longenough');
    await auth.requestSync();
    goOffline();

    await restart();
    expect(auth.isAuthenticated(), isTrue);
    await auth.requestSync();

    expect(auth.lifecycleState, ClientLifecycleState.signedInOffline);
    expect((await auth.getCurrentUser())!.name, 'Ada');
  });

  test('drops tokens that have outlived their database', () async {
    await api.saveTokens(accessToken: 'a', refreshToken: 'r');

    await restart();

    expect(auth.isAuthenticated(), isFalse);
    expect(await api.hasTokens(), isFalse);
  });

  test('signs out when the session is rejected, and keeps the data', () async {
    await auth.logIn('ada@example.com', 'longenough');
    await auth.requestSync();
    await capture('i1');
    server
      ..accessToken = 'access-5'
      ..refreshToken = 'revoked';

    final result = await auth.requestSync();

    expect(result.state, SyncState.sessionExpired);
    expect(auth.lifecycleState, ClientLifecycleState.signedOut);
    expect(auth.getSyncStatus().state, SyncState.sessionExpired);
    expect(await inboxItems(), hasLength(1));
    expect(await changeLog.pending(), hasLength(1));
  });

  group('logOut', () {
    setUp(() async {
      await auth.logIn('ada@example.com', 'longenough');
      await auth.requestSync();
      await capture('i1');
    });

    test('revokes the session and keeps the data', () async {
      await auth.logOut();

      expect(bodyOf('/auth/logout'), {'refreshToken': 'refresh-0'});
      expect(auth.lifecycleState, ClientLifecycleState.signedOut);
      expect(await api.hasTokens(), isFalse);
      expect(await inboxItems(), hasLength(1));
      expect(await changeLog.pending(), hasLength(1));
    });

    test('works without a connection', () async {
      goOffline();

      await auth.logOut();

      expect(auth.isAuthenticated(), isFalse);
      expect(await api.hasTokens(), isFalse);
    });

    test('can delete the data', () async {
      await auth.logOut(deleteLocalData: true);

      expect(await inboxItems(), isEmpty);
      expect(await changeLog.pending(), isEmpty);
      expect(auth.ownerId, isNot(records.ownerId));
      expect(auth.getSyncStatus().pendingCount, 0);
    });

    test('protects the data from other accounts', () async {
      await auth.logOut();
      server.requests.clear();

      await expectLater(
        auth.register('Grace', 'grace@example.com', 'longenough'),
        throwsA(
          isA<LocalDataOfOtherAccountException>()
              .having((e) => e.email, 'email', 'ada@example.com')
              .having((e) => e.unsentChangeCount, 'unsentChangeCount', 1),
        ),
      );
      // No account was created.
      expect(server.requests, isEmpty);

      server.user = {...server.user, 'id': records.otherOwnerId};
      await expectLater(
        auth.logInWithGoogle('token'),
        throwsA(isA<LocalDataOfOtherAccountException>()),
      );
      expect(await api.hasTokens(), isFalse);

      server.user = {...server.user, 'id': records.ownerId};
      await auth.logIn('ADA@example.com', 'longenough');
      expect(await inboxItems(), hasLength(1));
    });
  });

  group('Google', () {
    test('signs in with an ID token', () async {
      stop();
      await start(googleIdTokens: () async => 'google-token');

      final token = await auth.requestGoogleIdToken();
      await auth.logInWithGoogle(token!);

      expect(bodyOf('/auth/google'), {'idToken': 'google-token'});
      expect(auth.isAuthenticated(), isTrue);
    });

    test('is unavailable without a provider', () {
      expect(
        () => auth.requestGoogleIdToken(),
        throwsA(isA<GoogleSignInUnavailableException>()),
      );
    });
  });
}
