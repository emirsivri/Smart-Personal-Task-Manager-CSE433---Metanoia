import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/change_log.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';

/// Stores which Contexts are assigned to which Tasks.
///
/// The links have no id of their own, so this is no `SyncedRepository`. Like
/// there, every write stores the link and its outbox entry in one transaction.
class TaskContextRepository {
  TaskContextRepository(
    this._database,
    this._changeLog, {
    this._clock = DateTime.now,
  });

  final LocalDatabase _database;
  final ChangeLog _changeLog;
  final DateTime Function() _clock;

  /// Identifies a link in the outbox.
  static String recordIdOf(String taskId, String contextId) =>
      '$taskId:$contextId';

  /// Links the task to the context. Does nothing if they are linked already.
  Future<void> assign({
    required String taskId,
    required String contextId,
    required String ownerId,
  }) => _inTransaction(() async {
    final links = _database.taskContexts;
    final existing =
        await (_database.select(links)..where(
              (row) =>
                  row.taskId.equals(taskId) & row.contextId.equals(contextId),
            ))
            .getSingleOrNull();
    if (existing != null && !existing.deleted) {
      return;
    }
    final now = _clock();
    final link = TaskContextRecord(
      taskId: taskId,
      contextId: contextId,
      ownerId: ownerId,
      updatedAt: now,
      // The server may already know the link from an earlier assignment.
      version: existing?.version ?? 0,
      deleted: false,
    );
    await _database.into(links).insertOnConflictUpdate(link);
    await _log(link, ChangeOperation.upsert, now);
  });

  /// Removes the link. Does nothing if there is none.
  Future<void> unassign({required String taskId, required String contextId}) =>
      _tombstone(
        (row) => row.taskId.equals(taskId) & row.contextId.equals(contextId),
      );

  /// Removes all links of the task.
  Future<void> unassignAll(String taskId) =>
      _tombstone((row) => row.taskId.equals(taskId));

  Future<List<String>> findContextIdsForTask(String taskId) async => [
    for (final link in await _find((row) => row.taskId.equals(taskId)))
      link.contextId,
  ];

  Future<List<String>> findTaskIdsForContext(String contextId) async => [
    for (final link in await _find((row) => row.contextId.equals(contextId)))
      link.taskId,
  ];

  /// Returns the context ids of all tasks of the owner, by task id. Tasks
  /// without contexts are left out.
  Future<Map<String, Set<String>>> findContextIdsByTask(String ownerId) async {
    final contextIds = <String, Set<String>>{};
    for (final link in await _find((row) => row.ownerId.equals(ownerId))) {
      contextIds.putIfAbsent(link.taskId, () => {}).add(link.contextId);
    }
    return contextIds;
  }

  Future<List<TaskContextRecord>> _find(
    Expression<bool> Function($TaskContextsTable row) matches,
  ) =>
      (_database.select(_database.taskContexts)
            ..where((row) => matches(row) & row.deleted.equals(false))
            ..orderBy([
              (row) => OrderingTerm.asc(row.taskId),
              (row) => OrderingTerm.asc(row.contextId),
            ]))
          .get();

  Future<void> _tombstone(
    Expression<bool> Function($TaskContextsTable row) matches,
  ) => _inTransaction(() async {
    final now = _clock();
    for (final link in await _find(matches)) {
      final deleted = link.copyWith(deleted: true, updatedAt: now);
      await _database.update(_database.taskContexts).replace(deleted);
      await _log(deleted, ChangeOperation.delete, now);
    }
  });

  /// Atomic also when the caller already has a transaction open and handles a
  /// failure itself.
  Future<void> _inTransaction(Future<void> Function() work) =>
      _database.transaction(work, requireNew: true);

  Future<void> _log(
    TaskContextRecord link,
    ChangeOperation operation,
    DateTime now,
  ) => _changeLog.record(
    ChangeLogEntry(
      tableName: _database.taskContexts.actualTableName,
      recordId: recordIdOf(link.taskId, link.contextId),
      operation: operation,
      payload: link.toJson(),
      baseVersion: link.version,
      createdAt: now,
    ),
  );
}
