import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:sptm_client/infrastructure/local_storage/change_log.dart';
import 'package:sptm_client/infrastructure/local_storage/converters.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/repository.dart';
import 'package:sptm_client/infrastructure/local_storage/tables.dart';

/// Base of the repositories for synchronized tables.
///
/// Every write stores the entity and its outbox entry in one transaction and
/// stamps `updated_at`, which decides conflicts between devices.
abstract class SyncedRepository<
  T extends SyncedTable,
  R extends SyncedRecord,
  F
>
    implements Repository<R, F> {
  SyncedRepository(
    this.database,
    this._changeLog, {
    this._clock = DateTime.now,
  });

  @protected
  final LocalDatabase database;
  final ChangeLog _changeLog;
  final DateTime Function() _clock;

  @protected
  TableInfo<T, R> get table;

  /// Restricts [query] to the rows matching [filter].
  @protected
  void applyFilter(SimpleSelectStatement<T, R> query, F filter);

  /// The order in which [findAll] returns rows.
  @protected
  List<OrderingTerm Function(T)> get ordering => [
    (row) => OrderingTerm.asc(row.id),
  ];

  @override
  Future<R?> findById(String id, {bool includeDeleted = false}) {
    final query = database.select(table)..where((row) => row.id.equals(id));
    if (!includeDeleted) {
      query.where((row) => row.deleted.equals(false));
    }
    return query.getSingleOrNull();
  }

  @override
  Future<List<R>> findAll({F? filter, bool includeDeleted = false}) {
    final query = database.select(table)..orderBy(ordering);
    if (filter != null) {
      applyFilter(query, filter);
    }
    if (!includeDeleted) {
      query.where((row) => row.deleted.equals(false));
    }
    return query.get();
  }

  @override
  Future<void> save(R entity) => inTransaction(() => write(table, entity));

  @override
  Future<void> delete(String id) =>
      inTransaction(() => tombstone(table, (row) => row.id.equals(id)));

  /// Runs [work] atomically, also when the caller already has a transaction
  /// open and handles a failure of [work] itself.
  @protected
  Future<void> inTransaction(Future<void> Function() work) =>
      database.transaction(work, requireNew: true);

  /// Upserts [record] and logs it. Call this inside [inTransaction].
  @protected
  Future<void> write<T2 extends SyncedTable, R2 extends SyncedRecord>(
    TableInfo<T2, R2> table,
    R2 record,
  ) async {
    if (record.deleted) {
      throw ArgumentError.value(record, 'record', 'Use delete() instead');
    }
    final now = _clock();
    await database
        .into(table)
        .insertOnConflictUpdate(
          RawValuesInsertable<R2>({
            // Nulls are written explicitly, so cleared fields are cleared.
            ...(record as Insertable<R2>).toColumns(false),
            ..._updatedAt(now),
          }),
        );
    await _log(table, record.id, ChangeOperation.upsert, now);
  }

  /// Marks the matching rows as deleted and logs each of them. Call this inside
  /// [inTransaction].
  @protected
  Future<void> tombstone<T2 extends SyncedTable, R2 extends SyncedRecord>(
    TableInfo<T2, R2> table,
    Expression<bool> Function(T2 row) matches,
  ) async {
    final now = _clock();
    final rows =
        await (database.select(table)
              ..where((row) => matches(row) & row.deleted.equals(false))
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    for (final row in rows) {
      await (database.update(table)..where((t) => t.id.equals(row.id))).write(
        RawValuesInsertable<R2>({
          'deleted': const Constant(true),
          ..._updatedAt(now),
        }),
      );
      await _log(table, row.id, ChangeOperation.delete, now);
    }
  }

  Map<String, Expression> _updatedAt(DateTime now) => {
    'updated_at': Variable<String>(const UtcDateTimeConverter().toSql(now)),
  };

  /// Logs the row as it is now stored.
  Future<void> _log<T2 extends SyncedTable, R2 extends SyncedRecord>(
    TableInfo<T2, R2> table,
    String id,
    ChangeOperation operation,
    DateTime now,
  ) async {
    final stored = await (database.select(
      table,
    )..where((row) => row.id.equals(id))).getSingle();
    await _changeLog.record(
      ChangeLogEntry(
        tableName: table.actualTableName,
        recordId: id,
        operation: operation,
        payload: stored.toJson(),
        baseVersion: stored.version,
        createdAt: now,
      ),
    );
  }
}
