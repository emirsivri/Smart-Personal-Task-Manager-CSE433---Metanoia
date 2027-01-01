enum ConflictWinner { local, remote }

/// Decides between two changes of the same record: the later one wins
/// (SDD 3.6.1).
///
/// Mission Statement versions never compete, since all of them are kept.
class RecordConflictResolver {
  const RecordConflictResolver();

  /// Changes at the same instant are decided in favor of the server, so that
  /// all devices come to the same result.
  ConflictWinner resolve({
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
  }) => localUpdatedAt.isAfter(remoteUpdatedAt)
      ? ConflictWinner.local
      : ConflictWinner.remote;
}
