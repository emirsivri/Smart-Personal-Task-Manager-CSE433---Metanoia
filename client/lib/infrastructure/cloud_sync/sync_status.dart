enum SyncState {
  idle,
  syncing,

  /// The server cannot be reached.
  offline,

  /// The server failed or rejected the changes.
  error,

  /// The user has to sign in again.
  sessionExpired,
}

/// Tells the user that a change made on this device was replaced by a later one
/// from another device.
class SyncConflictNotice {
  const SyncConflictNotice({
    required this.tableName,
    required this.recordId,
    required this.localUpdatedAt,
    required this.remoteUpdatedAt,
    this.label,
  });

  final String tableName;
  final String recordId;

  /// The title, name or text of the change that was replaced, if it has one.
  final String? label;
  final DateTime localUpdatedAt;
  final DateTime remoteUpdatedAt;
}

/// What the Dashboard shows about synchronization.
class SyncStatus {
  const SyncStatus({
    this.state = SyncState.idle,
    this.lastSyncAt,
    this.pendingCount = 0,
    this.lastError,
    this.conflictNotices = const [],
  });

  final SyncState state;

  /// Null before the first synchronization.
  final DateTime? lastSyncAt;

  /// The number of changes that the server has not received yet.
  final int pendingCount;

  /// Why the last synchronization failed, or null if it did not.
  final String? lastError;
  final List<SyncConflictNotice> conflictNotices;
}

/// The outcome of one synchronization.
class SyncResult {
  const SyncResult({
    required this.state,
    this.sentCount = 0,
    this.receivedCount = 0,
    this.error,
  });

  /// [SyncState.idle] if it succeeded.
  final SyncState state;
  final int sentCount;

  /// The number of records that were received, also if a later step failed.
  final int receivedCount;
  final String? error;

  bool get isSuccessful => state == SyncState.idle;
}
