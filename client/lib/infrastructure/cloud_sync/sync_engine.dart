import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:sptm_client/infrastructure/cloud_sync/api_client.dart';
import 'package:sptm_client/infrastructure/cloud_sync/api_exceptions.dart';
import 'package:sptm_client/infrastructure/cloud_sync/connectivity_monitor.dart';
import 'package:sptm_client/infrastructure/cloud_sync/record_conflict_resolver.dart';
import 'package:sptm_client/infrastructure/cloud_sync/sync_status.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

/// Is told about the progress of the [SyncEngine].
abstract interface class SyncListener {
  void onSyncStatusChanged(SyncStatus status);

  /// Called after every synchronization, also if it failed.
  void onSyncCompleted(SyncResult result);
}

/// The session ended while a synchronization was waiting for the server.
class _SyncStoppedException implements Exception {
  const _SyncStoppedException();
}

/// Exchanges changes with the Sync Server: pushes the outbox, resolves
/// conflicts and pulls what other devices have changed (SDD 3.6.1, 3.7.3).
///
/// Between [start] and [stop] it synchronizes on its own.
class SyncEngine {
  SyncEngine({
    required this._database,
    required this._changeLog,
    required this._api,
    required this._connectivity,
    this._resolver = const RecordConflictResolver(),
    this._clock = DateTime.now,
  }) {
    _outboxChanges = _database
        .tableUpdates(TableUpdateQuery.onTable(_database.changeLogRows))
        .listen((_) => unawaited(refreshStatus()));
  }

  static const syncInterval = Duration(minutes: 15);
  static const firstRetryDelay = Duration(seconds: 30);

  /// How often one synchronization pushes again after resolving conflicts.
  /// Anything that is left then waits for the next one.
  static const _maxRounds = 3;

  final LocalDatabase _database;
  final ChangeLog _changeLog;
  final ApiClient _api;
  final ConnectivityMonitor _connectivity;
  final RecordConflictResolver _resolver;
  final DateTime Function() _clock;
  final _listeners = <SyncListener>{};

  late final StreamSubscription<void> _outboxChanges;
  StreamSubscription<bool>? _connectivityChanges;
  Timer? _timer;
  Timer? _retryTimer;
  var _failures = 0;

  var _status = const SyncStatus();
  Future<SyncResult>? _running;
  Future<SyncResult>? _followUp;

  /// Changes when the engine starts or stops, which ends the run in progress.
  var _session = 0;
  var _isDisposed = false;

  SyncStatus get status => _status;

  void subscribe(SyncListener listener) => _listeners.add(listener);

  void unsubscribe(SyncListener listener) => _listeners.remove(listener);

  /// Synchronizes now, every 15 minutes and when the connection is restored.
  void start() {
    stop();
    _timer = Timer.periodic(syncInterval, (_) => scheduleSync());
    _connectivityChanges = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
    scheduleSync();
  }

  /// Stops synchronizing, for example because the user has logged out. A run in
  /// progress does not change the database anymore.
  void stop() {
    _session++;
    _cancelTriggers();
    _setStatus(SyncStatus(pendingCount: _status.pendingCount));
  }

  void _cancelTriggers() {
    _timer?.cancel();
    _timer = null;
    _retryTimer?.cancel();
    unawaited(_connectivityChanges?.cancel());
    _connectivityChanges = null;
    _failures = 0;
  }

  void dispose() {
    stop();
    _isDisposed = true;
    _listeners.clear();
    unawaited(_outboxChanges.cancel());
  }

  void _onConnectivityChanged(bool isOnline) {
    if (isOnline) {
      scheduleSync();
    } else {
      _updateStatus(state: SyncState.offline);
    }
  }

  /// Synchronizes in the background.
  void scheduleSync() => unawaited(syncNow());

  /// Only one synchronization runs at a time. Calls during it share a single
  /// one that follows.
  Future<SyncResult> syncNow() {
    if (_running case final running?) {
      return _followUp ??= running.then((_) => null, onError: (_) => null).then(
        (_) {
          _followUp = null;
          return syncNow();
        },
      );
    }
    return _running = _run().whenComplete(() => _running = null);
  }

  /// Reads the last synchronization and the number of unsent changes again.
  Future<void> refreshStatus() async {
    if (_isDisposed) {
      return;
    }
    final state = await _database.getSyncState();
    if (_isDisposed) {
      return;
    }
    final pendingCount = await _changeLog.countPending();
    _setStatus(
      SyncStatus(
        state: _status.state,
        lastSyncAt: state.lastSyncAt,
        pendingCount: pendingCount,
        lastError: _status.lastError,
        conflictNotices: _status.conflictNotices,
      ),
    );
  }

  /// Forgets the conflicts that the user has seen.
  void dismissConflictNotices() => _setStatus(
    SyncStatus(
      state: _status.state,
      lastSyncAt: _status.lastSyncAt,
      pendingCount: _status.pendingCount,
      lastError: _status.lastError,
    ),
  );

  Future<SyncResult> _run() async {
    if (_isDisposed) {
      return const SyncResult(state: SyncState.idle);
    }
    final session = _session;
    _retryTimer?.cancel();
    if (!_connectivity.isOnline()) {
      _updateStatus(state: SyncState.offline);
      return _complete(const SyncResult(state: SyncState.offline));
    }
    _updateStatus(state: SyncState.syncing);
    final run = _SyncRun(session);
    try {
      var hasMore = true;
      for (var round = 0; hasMore && round < _maxRounds; round++) {
        hasMore = await _api.withRefresh(() => _pushAndPull(run));
      }
      _failures = 0;
      return await _finish(run, SyncState.idle);
    } on _SyncStoppedException {
      return const SyncResult(state: SyncState.idle);
    } on SessionExpiredException catch (error) {
      if (session == _session) {
        _cancelTriggers();
      }
      return _finish(run, SyncState.sessionExpired, error: error.message);
    } on ApiNetworkException catch (error) {
      return _finish(run, SyncState.offline, error: error.message, retry: true);
    } on ApiServerException catch (error) {
      return _finish(run, SyncState.error, error: error.message, retry: true);
    } on ApiException catch (error) {
      // Repeating it soon would only be rejected again.
      return _finish(run, SyncState.error, error: error.message);
    } on Object {
      if (session != _session) {
        return const SyncResult(state: SyncState.idle);
      }
      await _finish(
        run,
        SyncState.error,
        error: 'Something went wrong while synchronizing.',
      );
      rethrow;
    }
  }

  /// Returns whether there are changes that should be pushed right away.
  Future<bool> _pushAndPull(_SyncRun run) async {
    final changes = await _changeLog.pending();
    _requireCurrent(run);
    if (changes.isNotEmpty) {
      await _push(run, changes);
    }
    return _pull(run);
  }

  Future<void> _push(_SyncRun run, List<ChangeLogEntry> changes) async {
    final response = await _api.post('/sync/push', {
      'changes': [
        for (final change in changes)
          {
            'changeId': change.changeId,
            'tableName': change.tableName,
            'recordId': change.recordId,
            'operation': change.operation.sqlName,
            'baseVersion': change.baseVersion,
            'updatedAt': change.createdAt.toUtc().toIso8601String(),
            'payload': change.payload,
          },
      ],
    }, authenticated: true);
    _requireCurrent(run);
    final accepted = (response['acceptedIds'] as List).cast<String>();
    // Later changes of the same record compete together with the earlier ones.
    final latest = {
      for (final change in changes) (change.tableName, change.recordId): change,
    };
    final byId = {for (final change in changes) change.changeId: change};
    await _database.transaction(() async {
      await _changeLog.markSent(accepted);
      for (final conflict
          in (response['conflicts'] as List).cast<Map<String, dynamic>>()) {
        final changeId = conflict['changeId'] as String;
        final change = byId[changeId]!;
        final local = latest[(change.tableName, change.recordId)]!;
        final remote = _readChange(
          conflict['serverRecord'] as Map<String, dynamic>,
        );
        if (_localWins(local.createdAt, remote.updatedAt)) {
          await _changeLog.rebase([changeId], remote.version);
        } else {
          await _changeLog.markSent([changeId]);
          // The pull that follows brings the record of the server.
          if (change == local && remote.discardsContentOf(local)) {
            run.notices.add(_noticeOf(local, remote.updatedAt));
          }
        }
      }
    });
    run.sentCount += accepted.length;
  }

  Future<bool> _pull(_SyncRun run) async {
    final state = await _database.getSyncState();
    _requireCurrent(run);
    final response = await _api.get(
      '/sync/pull?since=${state.lastServerVersion}',
      authenticated: true,
    );
    _requireCurrent(run);
    final changes = [
      for (final change
          in (response['changes'] as List).cast<Map<String, dynamic>>())
        _readChange(change),
    ];
    final applied = await _database.applyRemote(
      changes,
      serverVersion: response['serverVersion'] as int,
      syncedAt: _clock().toUtc(),
      localWins: _localWins,
      isSnapshot: response['fullResyncRequired'] as bool,
    );
    run.receivedCount += changes.length;
    for (final discarded in applied.discarded) {
      run.notices.add(_noticeOf(discarded.local, discarded.remoteUpdatedAt));
    }
    return applied.needsPush;
  }

  bool _localWins(DateTime local, DateTime remote) =>
      _resolver.resolve(localUpdatedAt: local, remoteUpdatedAt: remote) ==
      ConflictWinner.local;

  void _requireCurrent(_SyncRun run) {
    if (run.session != _session) {
      throw const _SyncStoppedException();
    }
  }

  Future<SyncResult> _finish(
    _SyncRun run,
    SyncState state, {
    String? error,
    bool retry = false,
  }) async {
    if (run.session != _session) {
      return const SyncResult(state: SyncState.idle);
    }
    if (retry && _timer != null) {
      _scheduleRetry();
    }
    _updateStatus(
      state: state,
      error: error,
      conflictNotices: [..._status.conflictNotices, ...run.notices],
    );
    await refreshStatus();
    return _complete(
      SyncResult(
        state: state,
        sentCount: run.sentCount,
        receivedCount: run.receivedCount,
        error: error,
      ),
    );
  }

  void _scheduleRetry() {
    final seconds = firstRetryDelay.inSeconds * pow(2, min(_failures, 10));
    _failures++;
    _retryTimer = Timer(
      Duration(seconds: min(seconds.toInt(), syncInterval.inSeconds)),
      scheduleSync,
    );
  }

  SyncResult _complete(SyncResult result) {
    for (final listener in _listeners.toList()) {
      listener.onSyncCompleted(result);
    }
    return result;
  }

  void _updateStatus({
    required SyncState state,
    String? error,
    List<SyncConflictNotice>? conflictNotices,
  }) => _setStatus(
    SyncStatus(
      state: state,
      lastSyncAt: _status.lastSyncAt,
      pendingCount: _status.pendingCount,
      lastError: error,
      conflictNotices: conflictNotices ?? _status.conflictNotices,
    ),
  );

  void _setStatus(SyncStatus status) {
    if (_isDisposed) {
      return;
    }
    _status = status;
    for (final listener in _listeners.toList()) {
      listener.onSyncStatusChanged(status);
    }
  }

  static RemoteChange _readChange(Map<String, dynamic> json) => RemoteChange(
    tableName: json['tableName'] as String,
    version: json['version'] as int,
    deleted: json['deleted'] as bool,
    updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
    payload: json['payload'] as Map<String, dynamic>,
  );

  static SyncConflictNotice _noticeOf(
    ChangeLogEntry local,
    DateTime remoteUpdatedAt,
  ) => SyncConflictNotice(
    tableName: local.tableName,
    recordId: local.recordId,
    label:
        (local.payload['title'] ??
                local.payload['name'] ??
                local.payload['text'])
            as String?,
    localUpdatedAt: local.createdAt,
    remoteUpdatedAt: remoteUpdatedAt,
  );
}

/// What one synchronization has done so far.
class _SyncRun {
  _SyncRun(this.session);

  final int session;
  final notices = <SyncConflictNotice>[];
  var sentCount = 0;
  var receivedCount = 0;
}
