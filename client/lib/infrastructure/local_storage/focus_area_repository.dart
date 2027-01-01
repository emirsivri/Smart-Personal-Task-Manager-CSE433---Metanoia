import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';

/// Stores Focus Areas. Filters by Mission Statement id.
///
/// Whether a Focus Area may be deleted is decided by `MissionManagement`.
class FocusAreaRepository
    extends SyncedRepository<$FocusAreasTable, FocusAreaRecord, String> {
  FocusAreaRepository(super.database, super.changeLog, {super.clock});

  @override
  $FocusAreasTable get table => database.focusAreas;

  @override
  void applyFilter(
    SimpleSelectStatement<$FocusAreasTable, FocusAreaRecord> query,
    String filter,
  ) => query.where((row) => row.missionStatementId.equals(filter));
}
