import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Stores Subtasks in display order. Filters by task id.
class SubtaskRepository
    extends SyncedRepository<$SubtasksTable, SubtaskRecord, String> {
  SubtaskRepository(super.database, super.changeLog, {super.clock});

  @override
  $SubtasksTable get table => database.subtasks;

  @override
  List<OrderingTerm Function($SubtasksTable)> get ordering => [
    (row) => OrderingTerm.asc(row.position),
    ...super.ordering,
  ];

  @override
  void applyFilter(
    SimpleSelectStatement<$SubtasksTable, SubtaskRecord> query,
    String filter,
  ) => query.where((row) => row.taskId.equals(filter));
}
