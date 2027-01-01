import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/converters.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/synced_repository.dart';
import 'package:sptm_client/infrastructure/local_storage/task_context_repository.dart';

/// Restricts a task query. Criteria that are null do not restrict it.
class TaskRecordFilter {
  const TaskRecordFilter({
    this.focusAreaId,
    this.contextId,
    this.dueBefore,
    this.status,
    this.includeArchived = true,
  });

  final String? focusAreaId;
  final String? contextId;
  final DateTime? dueBefore;
  final String? status;
  final bool includeArchived;
}

/// Stores Tasks.
class TaskRepository
    extends SyncedRepository<$TasksTable, TaskRecord, TaskRecordFilter> {
  TaskRepository(super.database, super.changeLog, {super.clock})
    : _contextLinks = TaskContextRepository(database, changeLog, clock: clock);

  final TaskContextRepository _contextLinks;

  @override
  $TasksTable get table => database.tasks;

  @override
  void applyFilter(
    SimpleSelectStatement<$TasksTable, TaskRecord> query,
    TaskRecordFilter filter,
  ) {
    if (filter.focusAreaId case final focusAreaId?) {
      query.where((row) => row.focusAreaId.equals(focusAreaId));
    }
    if (filter.contextId case final contextId?) {
      final links = database.taskContexts;
      final taskIds = database.selectOnly(links)
        ..addColumns([links.taskId])
        ..where(
          links.contextId.equals(contextId) & links.deleted.equals(false),
        );
      query.where((row) => row.id.isInQuery(taskIds));
    }
    if (filter.dueBefore case final dueBefore?) {
      final limit = const UtcDateTimeConverter().toSql(dueBefore);
      query.where((row) => row.dueDate.isSmallerThanValue(limit));
    }
    if (filter.status case final status?) {
      query.where((row) => row.status.equals(status));
    }
    if (!filter.includeArchived) {
      query.where((row) => row.archived.equals(false));
    }
  }

  /// Deletes the task together with its subtasks, checklist items, time
  /// entries and links to contexts.
  @override
  Future<void> delete(String id) => inTransaction(() async {
    await tombstone(database.subtasks, (row) => row.taskId.equals(id));
    await tombstone(database.checklistItems, (row) => row.taskId.equals(id));
    await tombstone(database.timeSpentEntries, (row) => row.taskId.equals(id));
    await _contextLinks.unassignAll(id);
    await super.delete(id);
  });
}
