import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:uuid/uuid.dart';

enum ChangeOperation {
  upsert('UPSERT'),
  delete('DELETE');

  const ChangeOperation(this.sqlName);

  final String sqlName;
}

/// One local change waiting to be pushed to the Sync Server.
class ChangeLogEntry {
  ChangeLogEntry({
    required this.tableName,
    required this.recordId,
    required this.operation,
    required this.payload,
    required this.baseVersion,
    required this.createdAt,
    String? changeId,
  }) : changeId = changeId ?? const Uuid().v4();

  /// Lets the server recognize a change that is pushed twice.
  final String changeId;
  final String tableName;
  final String recordId;
  final ChangeOperation operation;

  /// Snapshot of the row, keyed by SQL column name.
  final Map<String, dynamic> payload;

  /// Server version of the row that this change is based on.
  final int baseVersion;
  final DateTime createdAt;
}

/// The outbox of local changes.
class ChangeLog {
  const ChangeLog(this._database);

  final LocalDatabase _database;

  /// Appends [change]. Call this in the transaction that changes the entity.
  Future<void> record(ChangeLogEntry change) async {
    if (!LocalDatabase.synchronizedTables.contains(change.tableName)) {
      throw ArgumentError.value(
        change.tableName,
        'tableName',
        'Must never be sent to the server',
      );
    }
    await _database
        .into(_database.changeLogRows)
        .insert(
          ChangeLogRowsCompanion.insert(
            changeId: change.changeId,
            changedTable: change.tableName,
            recordId: change.recordId,
            operation: change.operation.sqlName,
            payload: jsonEncode(change.payload),
            baseVersion: change.baseVersion,
            createdAt: change.createdAt,
          ),
        );
  }

  /// Returns the unsent changes, oldest first.
  Future<List<ChangeLogEntry>> pending() async {
    final query = _database.select(_database.changeLogRows)
      ..orderBy([(row) => OrderingTerm.asc(row.seq)]);
    return [
      for (final row in await query.get())
        ChangeLogEntry(
          changeId: row.changeId,
          tableName: row.changedTable,
          recordId: row.recordId,
          operation: ChangeOperation.values.firstWhere(
            (operation) => operation.sqlName == row.operation,
          ),
          payload: jsonDecode(row.payload) as Map<String, dynamic>,
          baseVersion: row.baseVersion,
          createdAt: row.createdAt,
        ),
    ];
  }

  /// Returns the number of unsent changes.
  Future<int> countPending() => _database.changeLogRows.count().getSingle();

  /// Removes changes that the server has accepted.
  Future<void> markSent(List<String> changeIds) async {
    await (_database.delete(
      _database.changeLogRows,
    )..where((row) => row.changeId.isIn(changeIds))).go();
  }

  /// Bases changes on [serverVersion], so that they win when pushed again.
  Future<void> rebase(List<String> changeIds, int serverVersion) async {
    await (_database.update(_database.changeLogRows)
          ..where((row) => row.changeId.isIn(changeIds)))
        .write(ChangeLogRowsCompanion(baseVersion: Value(serverVersion)));
  }
}
