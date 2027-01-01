import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/change_log.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';

/// Merges rows of the server into the database (SDD 3.6.1). Use it once, and
/// inside a transaction.
class RemoteChangeApplier {
  RemoteChangeApplier(
    this._database, {
    required this._now,
    required this._localWins,
  });

  /// The synchronized tables that can be replaced, each after the tables that
  /// its columns refer to.
  static const _references = {
    'mission_statement': <String, String>{},
    'mission_statement_version': {'mission_statement_id': 'mission_statement'},
    'focus_area': {'mission_statement_id': 'mission_statement'},
    'task': {
      'mission_statement_id': 'mission_statement',
      'focus_area_id': 'focus_area',
    },
    'subtask': {'task_id': 'task'},
    'checklist_item': {'task_id': 'task'},
    'context': <String, String>{},
    'task_context': {'task_id': 'task', 'context_id': 'context'},
    'inbox_item': <String, String>{},
    'deadline_representation': {'task_id': 'task'},
    'time_spent_entry': {'task_id': 'task'},
  };

  final LocalDatabase _database;
  final DateTime _now;
  final LocalWins _localWins;
  late final _changeLog = ChangeLog(_database);

  /// The unsent changes by table and record id, oldest first.
  final _pending = <(String, String), List<ChangeLogEntry>>{};
  final _discarded = <DiscardedChange>[];
  var _needsPush = false;

  /// If [isSnapshot], the changes are all records that exist on the server, and
  /// any others are removed.
  Future<AppliedChanges> apply(
    List<RemoteChange> changes, {
    required bool isSnapshot,
  }) async {
    for (final change in await _changeLog.pending()) {
      _pending
          .putIfAbsent((change.tableName, change.recordId), () => [])
          .add(change);
    }
    if (isSnapshot) {
      await _removeRecordsMissingFrom(changes);
    }
    for (final change in changes) {
      await _apply(change);
    }
    await _updateCurrentMissionVersion();
    await _mergeEqualContexts();
    return AppliedChanges(discarded: _discarded, needsPush: _needsPush);
  }

  Future<void> _apply(RemoteChange change) async {
    final key = (change.tableName, recordIdOf(change));
    final pending = _pending[key];
    if (pending != null) {
      final local = pending.last;
      if (_localWins(local.createdAt, change.updatedAt)) {
        await _rebase(change, pending);
        return;
      }
      await _changeLog.markSent([for (final entry in pending) entry.changeId]);
      _pending.remove(key);
      if (change.discardsContentOf(local)) {
        _discarded.add(
          DiscardedChange(local: local, remoteUpdatedAt: change.updatedAt),
        );
      }
    }
    if (change.tableName == 'mission_statement_version') {
      await _freeVersionNo(change);
    }
    await _database.writeRemoteChange(change);
  }

  /// Keeps the local record, so that its changes are accepted when they are
  /// pushed again.
  Future<void> _rebase(
    RemoteChange change,
    List<ChangeLogEntry> pending,
  ) async {
    await _changeLog.rebase([
      for (final entry in pending) entry.changeId,
    ], change.version);
    final key = keyOf(change);
    await _database.customStatement(
      'UPDATE ${change.tableName} SET version = ? '
      'WHERE ${[for (final column in key.keys) '$column = ?'].join(' AND ')}',
      [change.version, ...key.values],
    );
    _needsPush = true;
  }

  /// Devices number their offline versions independently, and the server decides
  /// which one keeps a number. Gives another local version with the number of
  /// [change] the next free one, until the server sends its final number.
  Future<void> _freeVersionNo(RemoteChange change) => _database.customStatement(
    '''
UPDATE mission_statement_version
SET version_no = (
  SELECT MAX(version_no) + 1 FROM mission_statement_version
  WHERE mission_statement_id = ?1
)
WHERE mission_statement_id = ?1 AND version_no = ?2 AND id <> ?3
''',
    [
      change.payload['mission_statement_id'],
      change.payload['version_no'],
      change.payload['id'],
    ],
  );

  /// The version that was written last is the current one. Every device comes to
  /// the same result, so this is not sent to the server.
  Future<void> _updateCurrentMissionVersion() async {
    final versions = _database.missionStatementVersions;
    for (final statement
        in await _database.select(_database.missionStatements).get()) {
      final latest =
          await (_database.select(versions)
                ..where(
                  (row) =>
                      row.missionStatementId.equals(statement.id) &
                      row.deleted.equals(false),
                )
                ..orderBy([
                  (row) => OrderingTerm.desc(row.createdAt),
                  (row) => OrderingTerm.desc(row.versionNo),
                ])
                ..limit(1))
              .getSingleOrNull();
      if (latest != null && latest.versionNo != statement.currentVersion) {
        await _database
            .update(_database.missionStatements)
            .replace(
              statement.copyWith(
                currentVersion: latest.versionNo,
                lastUpdated: latest.createdAt,
              ),
            );
      }
    }
  }

  /// Of Contexts with the same name that were created on different devices, the
  /// one that reached the server first remains.
  Future<void> _mergeEqualContexts() async {
    final active = await (_database.select(
      _database.contexts,
    )..where((row) => row.deleted.equals(false))).get();
    final groups = <(String, String), List<ContextRecord>>{};
    for (final context in active) {
      groups
          .putIfAbsent((context.ownerId, context.name.toLowerCase()), () => [])
          .add(context);
    }
    for (final group in groups.values) {
      group.sort(_byArrivalOnServer);
      for (final duplicate in group.skip(1)) {
        await _mergeContext(duplicate, into: group.first);
      }
    }
  }

  static int _byArrivalOnServer(ContextRecord a, ContextRecord b) {
    // Version 0 has not reached the server yet.
    if ((a.version == 0) != (b.version == 0)) {
      return a.version == 0 ? 1 : -1;
    }
    final byVersion = a.version.compareTo(b.version);
    return byVersion != 0 ? byVersion : a.id.compareTo(b.id);
  }

  Future<void> _mergeContext(
    ContextRecord duplicate, {
    required ContextRecord into,
  }) async {
    final table = _database.taskContexts;
    final links = await _database.select(table).get();
    final existing = {
      for (final link in links)
        if (link.contextId == into.id) link.taskId: link,
    };
    for (final link in links) {
      if (link.contextId != duplicate.id || link.deleted) {
        continue;
      }
      final replacement = existing[link.taskId];
      if (replacement == null || replacement.deleted) {
        final moved = TaskContextRecord(
          taskId: link.taskId,
          contextId: into.id,
          ownerId: link.ownerId,
          updatedAt: _now,
          version: replacement?.version ?? 0,
          deleted: false,
        );
        await _database.into(table).insertOnConflictUpdate(moved);
        await _log('task_context', moved.toJson(), ChangeOperation.upsert);
      }
      final removed = link.copyWith(deleted: true, updatedAt: _now);
      await _database.update(table).replace(removed);
      await _log('task_context', removed.toJson(), ChangeOperation.delete);
    }
    final removed = duplicate.copyWith(deleted: true, updatedAt: _now);
    await _database.update(_database.contexts).replace(removed);
    await _log('context', removed.toJson(), ChangeOperation.delete);
  }

  Future<void> _log(
    String tableName,
    Map<String, dynamic> payload,
    ChangeOperation operation,
  ) {
    _needsPush = true;
    return _changeLog.record(
      ChangeLogEntry(
        tableName: tableName,
        recordId: _keyIn(tableName, payload).values.join(':'),
        operation: operation,
        payload: payload,
        baseVersion: payload['version'] as int,
        createdAt: _now,
      ),
    );
  }

  /// Records that were never sent are kept, unless they belong to one that no
  /// longer exists. The account itself is never removed.
  Future<void> _removeRecordsMissingFrom(List<RemoteChange> snapshot) async {
    final existing = {
      for (final change in snapshot) (change.tableName, recordIdOf(change)),
    };
    final missing = <(String, String), Map<String, Object?>>{};
    for (final MapEntry(key: table, value: references) in _references.entries) {
      for (final row
          in await _database.customSelect('SELECT * FROM $table').get()) {
        final key = _keyIn(table, row.data);
        final id = (table, key.values.join(':'));
        final parentIsMissing = references.entries.any(
          (reference) =>
              missing.containsKey((reference.value, row.data[reference.key])),
        );
        if (!existing.contains(id) &&
            (parentIsMissing || !_pending.containsKey(id))) {
          missing[id] = key;
        }
      }
    }
    // Children first, because tasks restrict the removal of Focus Areas.
    for (final MapEntry(key: (table, _), value: key)
        in missing.entries.toList().reversed) {
      await _database.customStatement(
        'DELETE FROM $table '
        'WHERE ${[for (final column in key.keys) '$column = ?'].join(' AND ')}',
        [...key.values],
      );
    }
    for (final id in missing.keys) {
      if (_pending.remove(id) case final pending?) {
        await _changeLog.markSent([
          for (final entry in pending) entry.changeId,
        ]);
        _discarded.add(
          DiscardedChange(local: pending.last, remoteUpdatedAt: _now),
        );
      }
    }
  }

  /// The primary key columns with their values.
  static Map<String, Object?> keyOf(RemoteChange change) =>
      _keyIn(change.tableName, change.payload);

  static String recordIdOf(RemoteChange change) =>
      keyOf(change).values.join(':');

  static Map<String, Object?> _keyIn(
    String tableName,
    Map<String, Object?> row,
  ) => {
    for (final column
        in tableName == 'task_context'
            ? const ['task_id', 'context_id']
            : const ['id'])
      column: row[column],
  };
}
