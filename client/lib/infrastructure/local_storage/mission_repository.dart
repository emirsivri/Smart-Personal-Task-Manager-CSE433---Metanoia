import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Stores Mission Statements and their version history. Filters by owner id.
class MissionRepository
    extends
        SyncedRepository<
          $MissionStatementsTable,
          MissionStatementRecord,
          String
        > {
  MissionRepository(super.database, super.changeLog, {super.clock});

  @override
  $MissionStatementsTable get table => database.missionStatements;

  @override
  void applyFilter(
    SimpleSelectStatement<$MissionStatementsTable, MissionStatementRecord>
    query,
    String filter,
  ) => query.where((row) => row.ownerId.equals(filter));

  /// Saves [statement] together with its new, immutable [version].
  ///
  /// Fails without saving anything if that version already exists.
  Future<void> saveWithVersion(
    MissionStatementRecord statement,
    MissionStatementVersionRecord version,
  ) => inTransaction(() async {
    if (await _versionExists(version.id)) {
      throw StateError('Mission Statement versions are immutable.');
    }
    await write(table, statement);
    await write(database.missionStatementVersions, version);
  });

  /// Returns the version history, oldest first.
  Future<List<MissionStatementVersionRecord>> findVersions(
    String missionStatementId,
  ) =>
      (database.select(database.missionStatementVersions)
            ..where(
              (row) =>
                  row.missionStatementId.equals(missionStatementId) &
                  row.deleted.equals(false),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.versionNo)]))
          .get();

  /// Returns the highest version number, including deleted versions, or 0.
  ///
  /// After synchronizing, it can be higher than that of the current version.
  Future<int> findMaxVersionNo(String missionStatementId) async {
    final versions = database.missionStatementVersions;
    final highest = versions.versionNo.max();
    final query = database.selectOnly(versions)
      ..addColumns([highest])
      ..where(versions.missionStatementId.equals(missionStatementId));
    return (await query.getSingle()).read(highest) ?? 0;
  }

  /// Deletes the statement together with its version history.
  @override
  Future<void> delete(String id) => inTransaction(() async {
    await tombstone(
      database.missionStatementVersions,
      (row) => row.missionStatementId.equals(id),
    );
    await super.delete(id);
  });

  Future<bool> _versionExists(String id) async {
    final query = database.select(database.missionStatementVersions)
      ..where((row) => row.id.equals(id));
    return await query.getSingleOrNull() != null;
  }
}
