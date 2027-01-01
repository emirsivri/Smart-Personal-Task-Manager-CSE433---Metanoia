import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Stores Contexts by name, ignoring case. Filters by owner id.
///
/// That names are unique per owner is ensured by `GTDWorkflow`.
class ContextRepository
    extends SyncedRepository<$ContextsTable, ContextRecord, String> {
  ContextRepository(super.database, super.changeLog, {super.clock});

  @override
  $ContextsTable get table => database.contexts;

  @override
  List<OrderingTerm Function($ContextsTable)> get ordering => [
    (row) => OrderingTerm.asc(row.name.collate(Collate.noCase)),
    ...super.ordering,
  ];

  @override
  void applyFilter(
    SimpleSelectStatement<$ContextsTable, ContextRecord> query,
    String filter,
  ) => query.where((row) => row.ownerId.equals(filter));
}
