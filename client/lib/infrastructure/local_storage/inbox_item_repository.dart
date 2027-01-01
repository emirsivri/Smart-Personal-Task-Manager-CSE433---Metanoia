import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Restricts an Inbox query to one owner.
class InboxItemRecordFilter {
  const InboxItemRecordFilter({
    required this.ownerId,
    this.unprocessedOnly = false,
  });

  final String ownerId;
  final bool unprocessedOnly;
}

/// Stores InboxItems, oldest first.
class InboxItemRepository
    extends
        SyncedRepository<
          $InboxItemsTable,
          InboxItemRecord,
          InboxItemRecordFilter
        > {
  InboxItemRepository(super.database, super.changeLog, {super.clock});

  @override
  $InboxItemsTable get table => database.inboxItems;

  @override
  List<OrderingTerm Function($InboxItemsTable)> get ordering => [
    (row) => OrderingTerm.asc(row.capturedOn),
    ...super.ordering,
  ];

  @override
  void applyFilter(
    SimpleSelectStatement<$InboxItemsTable, InboxItemRecord> query,
    InboxItemRecordFilter filter,
  ) {
    query.where((row) => row.ownerId.equals(filter.ownerId));
    if (filter.unprocessedOnly) {
      query.where((row) => row.processed.equals(false));
    }
  }
}
