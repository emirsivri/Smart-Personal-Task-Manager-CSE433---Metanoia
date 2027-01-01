import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/converters.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Restricts a query for time entries to one owner. Other criteria that are
/// null do not restrict it.
class TimeSpentEntryRecordFilter {
  const TimeSpentEntryRecordFilter({
    required this.ownerId,
    this.taskId,
    this.fromDate,
    this.toDate,
  });

  final String ownerId;
  final String? taskId;

  /// The first day to include. Its time of day is ignored.
  final DateTime? fromDate;

  /// The last day to include. Its time of day is ignored.
  final DateTime? toDate;
}

/// Stores TimeSpentEntries, latest day first.
class TimeSpentEntryRepository
    extends
        SyncedRepository<
          $TimeSpentEntriesTable,
          TimeSpentEntryRecord,
          TimeSpentEntryRecordFilter
        > {
  TimeSpentEntryRepository(super.database, super.changeLog, {super.clock});

  @override
  $TimeSpentEntriesTable get table => database.timeSpentEntries;

  @override
  List<OrderingTerm Function($TimeSpentEntriesTable)> get ordering => [
    (row) => OrderingTerm.desc(row.date),
    ...super.ordering,
  ];

  @override
  void applyFilter(
    SimpleSelectStatement<$TimeSpentEntriesTable, TimeSpentEntryRecord> query,
    TimeSpentEntryRecordFilter filter,
  ) {
    query.where((row) => row.ownerId.equals(filter.ownerId));
    if (filter.taskId case final taskId?) {
      query.where((row) => row.taskId.equals(taskId));
    }
    if (filter.fromDate case final fromDate?) {
      final first = const DateConverter().toSql(fromDate);
      query.where((row) => row.date.isBiggerOrEqualValue(first));
    }
    if (filter.toDate case final toDate?) {
      final last = const DateConverter().toSql(toDate);
      query.where((row) => row.date.isSmallerOrEqualValue(last));
    }
  }
}
