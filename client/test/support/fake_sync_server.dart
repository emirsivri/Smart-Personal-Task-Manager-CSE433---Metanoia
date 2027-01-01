import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';

import 'in_memory_secure_key_store.dart';
import 'records.dart' as records;

/// Behaves like the Sync Server for a single user.
class FakeSyncServer {
  /// Keyed by table and record id, as sent in a pull.
  final stored = <(String, String), Map<String, dynamic>>{};
  final requests = <http.Request>[];
  var version = 0;
  var fullResyncRequired = false;

  Map<String, dynamic> user = {
    'id': records.ownerId,
    'name': 'Ada',
    'email': 'ada@example.com',
    'authProvider': 'LOCAL',
  };

  /// Only this access token is accepted. Each refresh creates a new one.
  var accessToken = 'access-0';
  var refreshToken = 'refresh-0';

  /// Answers instead of the server if it returns a response.
  FutureOr<http.Response?> Function(http.Request request)? intercept;

  late final http.Client client = MockClient(_handle);

  Iterable<String> get paths => requests.map((request) => request.url.path);

  Iterable<http.Request> requestsTo(String path) =>
      requests.where((request) => request.url.path == path);

  static http.Response json(Object body, [int status = HttpStatus.ok]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);

  static http.Response error(int status, String code, String message) =>
      json({'error': code, 'message': message}, status);

  /// Stores a change that another device has pushed.
  void put(
    String tableName,
    String recordId,
    Map<String, dynamic> payload, {
    required DateTime updatedAt,
    bool deleted = false,
  }) => stored[(tableName, recordId)] = {
    'tableName': tableName,
    'recordId': recordId,
    'version': ++version,
    'deleted': deleted,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'payload': payload,
  };

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    if (await intercept?.call(request) case final response?) {
      return response;
    }
    final path = request.url.path;
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    switch (path) {
      case '/auth/register' || '/auth/login' || '/auth/google':
        return json({
          'user': user,
          'accessToken': accessToken,
          'refreshToken': refreshToken,
        }, path == '/auth/register' ? HttpStatus.created : HttpStatus.ok);
      case '/auth/refresh':
        if (body['refreshToken'] != refreshToken) {
          return error(401, 'INVALID_TOKEN', 'Sign in again');
        }
        final next = accessToken.split('-').last;
        accessToken = 'access-${int.parse(next) + 1}';
        refreshToken = 'refresh-${int.parse(next) + 1}';
        return json({'accessToken': accessToken, 'refreshToken': refreshToken});
    }
    if (request.headers['Authorization'] != 'Bearer $accessToken') {
      return http.Response('', HttpStatus.unauthorized);
    }
    return switch (path) {
      '/auth/logout' => http.Response('', HttpStatus.noContent),
      '/sync/push' => _push(body),
      '/sync/pull' => _pull(int.parse(request.url.queryParameters['since']!)),
      _ => http.Response('', HttpStatus.notFound),
    };
  }

  http.Response _push(Map<String, dynamic> body) {
    final versionsBefore = {
      for (final MapEntry(:key, :value) in stored.entries)
        key: value['version'] as int,
    };
    final accepted = <String>[];
    final conflicts = <Map<String, dynamic>>[];
    for (final change
        in (body['changes'] as List).cast<Map<String, dynamic>>()) {
      final table = change['tableName'] as String;
      final key = (table, change['recordId'] as String);
      if ((versionsBefore[key] ?? 0) != change['baseVersion']) {
        conflicts.add({
          'changeId': change['changeId'],
          'tableName': table,
          'recordId': key.$2,
          'serverRecord': stored[key],
        });
        continue;
      }
      final payload = {...change['payload'] as Map<String, dynamic>};
      if (table == 'mission_statement_version') {
        payload['version_no'] = _freeVersionNo(key.$2, payload);
      }
      put(
        table,
        key.$2,
        payload,
        updatedAt: DateTime.parse(change['updatedAt'] as String),
        deleted: change['operation'] == 'DELETE',
      );
      accepted.add(change['changeId'] as String);
    }
    return json({
      'acceptedIds': accepted,
      'serverVersion': version,
      'conflicts': conflicts,
    });
  }

  /// A new version with a number that is taken gets the next free one.
  int _freeVersionNo(String id, Map<String, dynamic> payload) {
    final others = [
      for (final MapEntry(:key, :value) in stored.entries)
        if (key.$1 == 'mission_statement_version' && key.$2 != id)
          (value['payload'] as Map)['version_no'] as int,
    ];
    final wanted = payload['version_no'] as int;
    return others.contains(wanted)
        ? others.reduce((a, b) => a > b ? a : b) + 1
        : wanted;
  }

  http.Response _pull(int since) => json({
    'serverVersion': version,
    'fullResyncRequired': fullResyncRequired,
    'changes': [
      for (final record
          in stored.values.toList()..sort(
            (a, b) => (a['version'] as int).compareTo(b['version'] as int),
          ))
        if (fullResyncRequired || (record['version'] as int) > since) record,
    ],
  });
}

/// A key store that holds the tokens of a login to [server].
Future<InMemorySecureKeyStore> signedInKeyStore(FakeSyncServer server) async {
  final keyStore = InMemorySecureKeyStore();
  await keyStore.put(ApiClient.accessTokenName, server.accessToken);
  await keyStore.put(ApiClient.refreshTokenName, server.refreshToken);
  return keyStore;
}
