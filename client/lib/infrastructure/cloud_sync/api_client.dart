import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:sptm_client/infrastructure/cloud_sync/api_exceptions.dart';
import 'package:sptm_client/infrastructure/platform_services/secure_key_store.dart';

typedef JsonObject = Map<String, dynamic>;

/// Sends JSON requests to the Sync Server and holds the tokens of the session,
/// which are only ever stored in the [SecureKeyStore].
///
/// All requests throw an [ApiException] if they do not succeed.
class ApiClient {
  ApiClient({
    required this._keyStore,
    http.Client? httpClient,
    String baseUrl = defaultBaseUrl,
  }) : _http = httpClient ?? http.Client(),
       _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl;

  /// Set with `--dart-define=SPTM_API_URL=https://...`.
  static const defaultBaseUrl = String.fromEnvironment(
    'SPTM_API_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const requestTimeout = Duration(seconds: 10);

  /// Names of the tokens in the [SecureKeyStore].
  static const accessTokenName = 'sptm.access_token';
  static const refreshTokenName = 'sptm.refresh_token';

  final SecureKeyStore _keyStore;
  final http.Client _http;
  final String _baseUrl;

  /// Changes with every login and logout, so that a late answer to a refresh
  /// cannot bring back a session that has ended.
  var _session = 0;
  Future<void>? _refreshing;

  /// Returns an empty map if the response has no body.
  Future<JsonObject> post(
    String path,
    JsonObject body, {
    bool authenticated = false,
  }) => _send('POST', path, body: body, authenticated: authenticated);

  /// Returns an empty map if the response has no body.
  Future<JsonObject> get(String path, {bool authenticated = false}) =>
      _send('GET', path, authenticated: authenticated);

  /// Runs [action]. If the access token was rejected, renews it and runs
  /// [action] once more.
  ///
  /// Throws a [SessionExpiredException] if that does not help.
  Future<T> withRefresh<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnauthorizedException {
      await refreshToken();
    }
    final session = _session;
    try {
      return await action();
    } on ApiUnauthorizedException {
      if (session == _session) {
        await clearTokens();
      }
      throw const SessionExpiredException();
    }
  }

  /// Replaces both tokens. Refresh tokens can only be used once, so concurrent
  /// calls share one request.
  ///
  /// Throws a [SessionExpiredException] and removes the tokens if the server
  /// rejects the refresh token.
  Future<void> refreshToken() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<void> _refresh() async {
    final session = _session;
    final token = await _keyStore.get(refreshTokenName);
    if (token == null) {
      throw const SessionExpiredException();
    }
    final JsonObject tokens;
    try {
      tokens = await post('/auth/refresh', {'refreshToken': token});
    } on ApiUnauthorizedException {
      if (session == _session) {
        await clearTokens();
      }
      throw const SessionExpiredException();
    }
    if (session != _session) {
      throw const SessionExpiredException();
    }
    await _store(tokens['accessToken'], tokens['refreshToken']);
  }

  /// Starts a session with the tokens of a login.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) {
    _session++;
    return _store(accessToken, refreshToken);
  }

  Future<void> _store(Object? accessToken, Object? refreshToken) async {
    if (accessToken is! String || refreshToken is! String) {
      throw const ApiServerException(HttpStatus.ok);
    }
    await _keyStore.put(accessTokenName, accessToken);
    await _keyStore.put(refreshTokenName, refreshToken);
  }

  Future<void> clearTokens() async {
    _session++;
    await _keyStore.delete(accessTokenName);
    await _keyStore.delete(refreshTokenName);
  }

  Future<bool> hasTokens() async =>
      await _keyStore.get(refreshTokenName) != null;

  /// Returns null if there is no readable access token.
  Future<DateTime?> getAccessTokenExpiry() async {
    final parts = (await _keyStore.get(accessTokenName))?.split('.');
    if (parts == null || parts.length != 3) {
      return null;
    }
    try {
      final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return claims is JsonObject && claims['exp'] is int
          ? DateTime.fromMillisecondsSinceEpoch(
              (claims['exp'] as int) * 1000,
              isUtc: true,
            )
          : null;
    } on FormatException {
      return null;
    }
  }

  /// Ends the session, also on the server if it can be reached.
  Future<void> revokeTokens() async {
    try {
      await withRefresh(
        () async => post('/auth/logout', {
          'refreshToken': await _keyStore.get(refreshTokenName) ?? '',
        }, authenticated: true),
      ).timeout(requestTimeout);
    } on ApiException {
      // The refresh token expires on its own.
    } on TimeoutException {
      // Same here.
    } finally {
      await clearTokens();
    }
  }

  void close() => _http.close();

  Future<JsonObject> _send(
    String method,
    String path, {
    JsonObject? body,
    required bool authenticated,
  }) async {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json; charset=utf-8'
        ..body = jsonEncode(body);
    }
    if (authenticated) {
      final token = await _keyStore.get(accessTokenName);
      if (token == null) {
        throw const ApiUnauthorizedException();
      }
      request.headers['Authorization'] = 'Bearer $token';
    }
    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const ApiNetworkException();
    } on http.ClientException {
      throw const ApiNetworkException();
    } on IOException {
      throw const ApiNetworkException();
    }
    return _read(response);
  }

  static JsonObject _read(http.Response response) {
    final status = response.statusCode;
    JsonObject? json;
    try {
      // The server always sends UTF-8, but does not always say so.
      final text = utf8.decode(response.bodyBytes);
      json = text.trim().isEmpty ? {} : jsonDecode(text) as JsonObject;
    } on FormatException {
      json = null;
    } on TypeError {
      json = null;
    }
    if (status >= 200 && status < 300 && json != null) {
      return json;
    }
    // Spring Security rejects a missing or expired token without a body.
    final code = json?['error'] as String?;
    final message = json?['message'] as String?;
    if (status == HttpStatus.unauthorized) {
      throw message == null
          ? const ApiUnauthorizedException()
          : ApiUnauthorizedException(message);
    }
    if (status >= 400 && status < 500) {
      throw ApiErrorException(
        status,
        code ?? 'UNKNOWN',
        message ?? 'The server rejected the request.',
      );
    }
    throw message == null
        ? ApiServerException(status, code: code)
        : ApiServerException(status, code: code, message: message);
  }
}
