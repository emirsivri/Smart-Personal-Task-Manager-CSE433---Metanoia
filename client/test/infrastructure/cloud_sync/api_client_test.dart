import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';

import '../../support/fake_sync_server.dart';
import '../../support/in_memory_secure_key_store.dart';

void main() {
  late FakeSyncServer server;
  late InMemorySecureKeyStore keyStore;
  late ApiClient api;

  setUp(() async {
    server = FakeSyncServer();
    keyStore = await signedInKeyStore(server);
    api = ApiClient(
      keyStore: keyStore,
      httpClient: server.client,
      baseUrl: 'https://sptm.test/',
    );
  });

  Future<Object?> pull() => api.get('/sync/pull?since=0', authenticated: true);

  test('sends JSON, and the access token only where it is needed', () async {
    await api.post('/auth/login', {'email': 'zoë@example.com'});
    await pull();

    final [login, sync] = server.requests;
    expect(login.url.toString(), 'https://sptm.test/auth/login');
    expect(login.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(login.body), {'email': 'zoë@example.com'});
    expect(login.headers, isNot(contains('Authorization')));
    expect(sync.headers['Authorization'], 'Bearer access-0');
  });

  test('sends nothing without an access token', () async {
    await api.clearTokens();

    expect(await api.hasTokens(), isFalse);
    await expectLater(pull(), throwsA(isA<ApiUnauthorizedException>()));
    expect(server.requests, isEmpty);
  });

  test('understands a 401 without a body', () async {
    server.accessToken = 'access-5';

    await expectLater(pull(), throwsA(isA<ApiUnauthorizedException>()));
  });

  group('errors', () {
    Future<void> expectError(
      FutureOr<http.Response> Function() respond,
      Matcher matcher,
    ) async {
      server.intercept = (_) => respond();
      await expectLater(api.post('/auth/login', {}), throwsA(matcher));
    }

    test('4xx keeps the code and message of the server', () async {
      await expectError(
        () => FakeSyncServer.error(423, 'ACCOUNT_LOCKED', 'Gesperrt für 5 min'),
        isA<ApiErrorException>()
            .having((e) => e.statusCode, 'statusCode', 423)
            .having((e) => e.code, 'code', 'ACCOUNT_LOCKED')
            .having((e) => e.message, 'message', 'Gesperrt für 5 min'),
      );
    });

    test('5xx, and answers that are not from the server', () async {
      await expectError(
        () => http.Response('<html>Bad gateway</html>', 502),
        isA<ApiServerException>(),
      );
      await expectError(
        () => http.Response('<html>Hotel Wi-Fi</html>', 200),
        isA<ApiServerException>(),
      );
      await expectError(
        () => http.Response('[]', 200),
        isA<ApiServerException>(),
      );
    });

    test('no connection', () async {
      await expectError(
        () => throw const SocketException('refused'),
        isA<ApiNetworkException>(),
      );
      await expectError(
        () => throw http.ClientException('reset'),
        isA<ApiNetworkException>(),
      );
    });
  });

  // testWidgets, because it controls the time.
  testWidgets('gives up after 10 seconds', (tester) async {
    final slow = ApiClient(
      keyStore: keyStore,
      httpClient: MockClient((_) => Completer<http.Response>().future),
    );
    Object? error;
    unawaited(
      slow
          .post('/auth/login', {})
          .then((_) {}, onError: (Object e) => error = e),
    );

    await tester.pump(const Duration(milliseconds: 9900));
    expect(error, isNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(error, isA<ApiNetworkException>());
  });

  group('an expired access token', () {
    setUp(() => server.accessToken = 'access-5');

    test('is renewed silently, and the request repeated once', () async {
      await api.withRefresh(pull);

      expect(server.paths, ['/sync/pull', '/auth/refresh', '/sync/pull']);
      expect(server.requests.last.headers['Authorization'], 'Bearer access-6');
      expect(await keyStore.get(ApiClient.refreshTokenName), 'refresh-6');
    });

    test('is renewed by a single request for concurrent callers', () async {
      await Future.wait([api.refreshToken(), api.refreshToken()]);

      expect(server.requestsTo('/auth/refresh'), hasLength(1));
      expect(await api.hasTokens(), isTrue);
    });

    test('ends the session if it cannot be renewed', () async {
      server.refreshToken = 'revoked';

      await expectLater(
        api.withRefresh(pull),
        throwsA(isA<SessionExpiredException>()),
      );
      expect(await api.hasTokens(), isFalse);
      expect(await keyStore.get(ApiClient.accessTokenName), isNull);
    });

    test('ends the session if the new one is rejected as well', () async {
      server.intercept = (request) =>
          request.url.path == '/sync/pull' ? http.Response('', 401) : null;

      await expectLater(
        api.withRefresh(pull),
        throwsA(isA<SessionExpiredException>()),
      );
      expect(server.requestsTo('/sync/pull'), hasLength(2));
      expect(await api.hasTokens(), isFalse);
    });

    test('keeps the tokens while the server is unreachable', () async {
      server.intercept = (request) => request.url.path == '/auth/refresh'
          ? throw const SocketException('offline')
          : null;

      await expectLater(
        api.withRefresh(pull),
        throwsA(isA<ApiNetworkException>()),
      );
      expect(await api.hasTokens(), isTrue);
    });

    test('a late answer does not bring back a session that ended', () async {
      final answer = Completer<http.Response>();
      server.intercept = (_) => answer.future;
      final refresh = expectLater(
        api.refreshToken(),
        throwsA(isA<SessionExpiredException>()),
      );
      await pumpEventQueue();
      await api.clearTokens();
      answer.complete(
        FakeSyncServer.json({'accessToken': 'a', 'refreshToken': 'r'}),
      );

      await refresh;
      expect(await api.hasTokens(), isFalse);
    });
  });

  test('logs out with a renewed token, and without a connection', () async {
    server.accessToken = 'access-5';
    await api.revokeTokens();
    final logout = server.requestsTo('/auth/logout').last;
    expect(jsonDecode(logout.body), {'refreshToken': 'refresh-6'});
    expect(await api.hasTokens(), isFalse);

    await api.saveTokens(accessToken: 'a', refreshToken: 'r');
    server.intercept = (_) => throw const SocketException('offline');
    await api.revokeTokens();
    expect(await api.hasTokens(), isFalse);
  });

  test('reads when the access token expires', () async {
    final expiry = DateTime.utc(2026, 12, 1, 9, 15);
    final claims = base64Url.encode(
      utf8.encode(jsonEncode({'exp': expiry.millisecondsSinceEpoch ~/ 1000})),
    );
    expect(await api.getAccessTokenExpiry(), isNull);

    await api.saveTokens(
      accessToken: 'header.${claims.replaceAll('=', '')}.signature',
      refreshToken: 'r',
    );

    expect(await api.getAccessTokenExpiry(), expiry);
  });
}
