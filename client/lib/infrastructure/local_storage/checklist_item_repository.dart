import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Stores ChecklistItems in display order. Filters by task id.
class ChecklistItemRepository
    extends
        SyncedRepository<$ChecklistItemsTable, ChecklistItemRecord, String> {
  ChecklistItemRepository(super.database, super.changeLog, {super.clock});

  @override
  $ChecklistItemsTable get table => database.checklistItems;

  @override
  List<OrderingTerm Function($ChecklistItemsTable)> get ordering => [
    (row) => OrderingTerm.asc(row.position),
    ...super.ordering,
  ];

  @override
  void applyFilter(
    SimpleSelectStatement<$ChecklistItemsTable, ChecklistItemRecord> query,
    String filter,
  ) => query.where((row) => row.taskId.equals(filter));
}
