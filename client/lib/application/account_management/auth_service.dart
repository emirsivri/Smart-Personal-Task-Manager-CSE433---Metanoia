import 'dart:async';

import 'package:sptm_client/application/account_management/auth_changed_listener.dart';
import 'package:sptm_client/application/account_management/auth_exceptions.dart';
import 'package:sptm_client/application/account_management/client_lifecycle_state.dart';
import 'package:sptm_client/application/account_management/day_of_week.dart';
import 'package:sptm_client/application/account_management/session.dart';
import 'package:sptm_client/application/account_management/user.dart';
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

/// Lets the user choose a Google account. Returns its ID token, or null if the
/// user cancels.
typedef GoogleIdTokenProvider = Future<String?> Function();

/// Facade of `AccountManagement`: login, logout and synchronization (FR-9).
///
/// The data on a device belongs to one account at a time. What the user creates
/// before the first login is taken over by the account they sign in with.
class AuthService implements SyncListener {
  /// Call [restoreSession] before anything else.
  AuthService({
    required this._accounts,
    required this._changeLog,
    required this._api,
    required this._sync,
    this._googleIdTokens,
  }) {
    _sync.subscribe(this);
  }

  /// The server checks addresses more strictly. This only finds typing errors.
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+$');
  static const _minPasswordLength = 8;

  final UserAccountRepository _accounts;
  final ChangeLog _changeLog;
  final ApiClient _api;
  final SyncEngine _sync;
  final GoogleIdTokenProvider? _googleIdTokens;
  final _listeners = <AuthChangedListener>{};

  var _state = ClientLifecycleState.starting;
  late String _ownerId;

  /// The id of the user who owns the data on this device, also while signed
  /// out.
  String get ownerId => _ownerId;

  ClientLifecycleState get lifecycleState =>
      _state.isSignedIn && _sync.status.state == SyncState.offline
      ? ClientLifecycleState.signedInOffline
      : _state;

  void subscribe(AuthChangedListener listener) => _listeners.add(listener);

  void unsubscribe(AuthChangedListener listener) => _listeners.remove(listener);

  void dispose() {
    _sync.unsubscribe(this);
    _listeners.clear();
  }

  /// Continues the session of the last start, if there is one. Its tokens are
  /// checked by the synchronization that this starts in the background.
  Future<void> restoreSession() async {
    final owner = await _accounts.getOwner();
    _ownerId = owner.id;
    final isPlaceholder = owner.email == localUserEmail;
    _setState(
      isPlaceholder
          ? ClientLifecycleState.firstRun
          : ClientLifecycleState.unlocking,
    );
    await _sync.refreshStatus();
    if (!await _api.hasTokens()) {
      _setState(ClientLifecycleState.signedOut);
    } else if (isPlaceholder) {
      // The keychain can outlive the database, for example on iOS.
      await _api.clearTokens();
      _setState(ClientLifecycleState.signedOut);
    } else {
      _enterSession();
    }
  }

  /// Creates an account and signs in.
  ///
  /// Throws an [AuthException] if that is not possible.
  Future<User> register(String name, String email, String password) async {
    _validate({
      AuthField.name: name.trim().isEmpty ? 'Enter your name.' : null,
      AuthField.email: _checkEmail(email),
      AuthField.password: password.length < _minPasswordLength
          ? 'Use at least $_minPasswordLength characters.'
          : null,
    });
    await _requireSameAccount(email: email);
    return _signIn('/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });
  }

  /// Throws an [AuthException] if the user cannot be signed in.
  Future<User> logIn(String email, String password) async {
    _validate({
      AuthField.email: _checkEmail(email),
      AuthField.password: password.isEmpty ? 'Enter your password.' : null,
    });
    await _requireSameAccount(email: email);
    return _signIn('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
  }

  /// Signs in with an ID token of Google, creating the account if necessary.
  ///
  /// Throws an [AuthException] if the user cannot be signed in.
  Future<User> logInWithGoogle(String idToken) =>
      _signIn('/auth/google', {'idToken': idToken});

  /// Lets the user choose a Google account for [logInWithGoogle]. Returns null
  /// if they cancel.
  ///
  /// Throws a [GoogleSignInUnavailableException] if the app has no support for
  /// it on this platform.
  Future<String?> requestGoogleIdToken() =>
      _googleIdTokens?.call() ??
      (throw const GoogleSignInUnavailableException());

  /// Signs out, also without a connection (SDD 3.7.2).
  ///
  /// The data stays on the device for the next login, together with changes that
  /// were not sent yet, unless [deleteLocalData] is set.
  Future<void> logOut({bool deleteLocalData = false}) async {
    final wasSignedIn = _state.isSignedIn;
    _sync.stop();
    if (wasSignedIn) {
      await _api.revokeTokens();
    } else {
      await _api.clearTokens();
    }
    if (deleteLocalData) {
      await _accounts.wipeUserData();
      _ownerId = (await _accounts.getOwner()).id;
    }
    await _sync.refreshStatus();
    _setState(ClientLifecycleState.signedOut);
  }

  /// Lets the user work without an account or connection. A later login takes
  /// over what they have created.
  Future<void> continueOffline() async =>
      _setState(ClientLifecycleState.localOnly);

  /// Returns null unless the user is signed in.
  Future<User?> getCurrentUser() async =>
      isAuthenticated() ? _toUser(await _accounts.getOwner()) : null;

  /// Returns null unless the user is signed in.
  Future<Session?> getSession() async {
    final expiresAt = await _api.getAccessTokenExpiry();
    return !isAuthenticated() || expiresAt == null
        ? null
        : Session(userId: _ownerId, expiresAt: expiresAt);
  }

  bool isAuthenticated() => _state.isSignedIn;

  /// Synchronizes now. Connection problems are part of the result.
  ///
  /// Throws a [NotSignedInException] unless the user is signed in.
  Future<SyncResult> requestSync() async {
    if (!isAuthenticated()) {
      throw const NotSignedInException();
    }
    return _sync.syncNow();
  }

  SyncStatus getSyncStatus() => _sync.status;

  /// Hides the conflicts in [getSyncStatus] that the user has seen.
  void dismissConflictNotices() => _sync.dismissConflictNotices();

  @override
  void onSyncStatusChanged(SyncStatus status) {
    if (status.state == SyncState.sessionExpired && _state.isSignedIn) {
      _state = ClientLifecycleState.signedOut;
    }
    _notify();
  }

  @override
  void onSyncCompleted(SyncResult result) {
    for (final listener in _listeners.toList()) {
      listener.onSyncCompleted(result);
    }
  }

  Future<User> _signIn(String path, Map<String, dynamic> request) async {
    final response = await _post(path, request);
    final account = response['user'] as Map<String, dynamic>;
    final id = account['id'] as String;
    // Google only now tells which account it is.
    await _requireSameAccount(id: id);
    await _accounts.migrateLocalUserToAccount(
      id: id,
      name: account['name'] as String,
      email: account['email'] as String,
      authProvider: account['authProvider'] as String,
    );
    _ownerId = id;
    await _api.saveTokens(
      accessToken: response['accessToken'] as String,
      refreshToken: response['refreshToken'] as String,
    );
    _enterSession();
    return _toUser(await _accounts.getOwner());
  }

  void _enterSession() {
    _setState(ClientLifecycleState.signedInOnline);
    _sync.start();
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> request,
  ) async {
    try {
      return await _api.post(path, request);
    } on ApiException catch (error) {
      throw switch (error) {
        ApiUnauthorizedException(:final message) => InvalidCredentialsException(
          message,
        ),
        ApiNetworkException() => const AuthServerUnreachableException(),
        ApiErrorException(code: 'EMAIL_ALREADY_IN_USE') =>
          const EmailAlreadyInUseException(),
        ApiErrorException(code: 'ACCOUNT_LOCKED') =>
          const AccountLockedException(),
        ApiServerException(code: 'GOOGLE_SIGN_IN_NOT_CONFIGURED') =>
          const GoogleSignInUnavailableException(),
        _ => AuthServerException(error.message),
      };
    }
  }

  /// Checked before the request where possible, so that no account is created
  /// that then cannot be used.
  Future<void> _requireSameAccount({String? id, String? email}) async {
    final owner = await _accounts.getOwner();
    final isSame =
        owner.email == localUserEmail ||
        (id != null
            ? owner.id == id
            : owner.email.toLowerCase() == email!.trim().toLowerCase());
    if (!isSame) {
      throw LocalDataOfOtherAccountException(
        owner.email,
        await _changeLog.countPending(),
      );
    }
  }

  static String? _checkEmail(String email) =>
      _emailPattern.hasMatch(email.trim())
      ? null
      : 'Enter a valid email address.';

  static void _validate(Map<AuthField, String?> results) {
    final errors = {
      for (final MapEntry(:key, :value) in results.entries) key: ?value,
    };
    if (errors.isNotEmpty) {
      throw AuthValidationException(errors);
    }
  }

  void _setState(ClientLifecycleState state) {
    _state = state;
    _notify();
  }

  void _notify() {
    for (final listener in _listeners.toList()) {
      listener.onAuthChanged();
    }
  }

  static User _toUser(UserAccountRecord record) => User(
    id: record.id,
    name: record.name,
    email: record.email,
    weeklyReviewDay: DayOfWeek.fromSqlName(record.weeklyReviewDay),
    weeklyReviewTime: record.weeklyReviewTime,
    reviewReminderEnabled: record.reviewReminderEnabled,
    lastReviewAt: record.lastReviewAt,
  );
}
