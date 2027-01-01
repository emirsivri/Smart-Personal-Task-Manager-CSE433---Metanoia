/// Schema version 1, as specified in `docs/spec/database-schema.md`.
///
/// Row classes end in `Record` to keep them apart from the domain entities of
/// the Application layer. Enumerations are stored under their domain names.
library;

import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/converters.dart';

/// What the repositories need to know about a synchronized row.
abstract interface class SyncedRecord {
  String get id;
  int get version;
  bool get deleted;
  Map<String, dynamic> toJson();
}

/// Columns shared by all synchronized tables.
mixin SyncColumns on Table {
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  IntColumn get version => integer().withDefault(const Constant(0))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
}

/// A synchronized table whose rows have their own id and belong to a user.
mixin SyncedTable on SyncColumns {
  TextColumn get id => text()();
  TextColumn get ownerId => text().references(UserAccounts, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Server-only columns (password hash, lockout, data key) are left out.
@DataClassName('UserAccountRecord')
class UserAccounts extends Table with SyncColumns {
  @override
  String get tableName => 'user_account';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get authProvider => text()();
  TextColumn get weeklyReviewDay =>
      text().withDefault(const Constant('Sunday'))();
  TextColumn get weeklyReviewTime =>
      text().withDefault(const Constant('19:00'))();
  BoolColumn get reviewReminderEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get lastReviewAt =>
      text().map(const UtcDateTimeConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {email},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK (auth_provider IN ('LOCAL', 'GOOGLE'))",
    "CHECK (weekly_review_day IN ('Monday', 'Tuesday', 'Wednesday', "
        "'Thursday', 'Friday', 'Saturday', 'Sunday'))",
  ];
}

@DataClassName.custom(
  name: 'MissionStatementRecord',
  implementing: [SyncedRecord],
)
class MissionStatements extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'mission_statement';

  IntColumn get currentVersion => integer()();
  TextColumn get lastUpdated => text().map(const UtcDateTimeConverter())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (id = owner_id)',
    'CHECK (current_version >= 1)',
  ];
}

@DataClassName.custom(
  name: 'MissionStatementVersionRecord',
  implementing: [SyncedRecord],
)
class MissionStatementVersions extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'mission_statement_version';

  TextColumn get missionStatementId =>
      text().references(MissionStatements, #id)();
  IntColumn get versionNo => integer()();
  TextColumn get content => text().named('text')();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {missionStatementId, versionNo},
  ];
}

@DataClassName.custom(name: 'FocusAreaRecord', implementing: [SyncedRecord])
class FocusAreas extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'focus_area';

  TextColumn get missionStatementId =>
      text().references(MissionStatements, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
}

@DataClassName.custom(name: 'TaskRecord', implementing: [SyncedRecord])
class Tasks extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'task';

  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get dueDate =>
      text().map(const UtcDateTimeConverter()).nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get priority => text()();
  TextColumn get status => text()();
  TextColumn get quadrant => text().nullable()();
  BoolColumn get nextAction => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get missionStatementId =>
      text().nullable().references(MissionStatements, #id)();
  TextColumn get focusAreaId => text().nullable().references(
    FocusAreas,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get sourceAppointmentRef => text().nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK (title <> '')",
    "CHECK (priority IN ('High', 'Medium', 'Low'))",
    "CHECK (status IN ('NotStarted', 'InProgress', 'Completed', "
        "'Deferred'))",
    "CHECK (quadrant IN ('Q1', 'Q2', 'Q3', 'Q4'))",
    'CHECK ((mission_statement_id IS NOT NULL AND focus_area_id IS NULL) OR '
        '(mission_statement_id IS NULL AND focus_area_id IS NOT NULL))',
    "CHECK (archived = 0 OR status = 'Completed')",
  ];
}

@DataClassName.custom(name: 'SubtaskRecord', implementing: [SyncedRecord])
class Subtasks extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'subtask';

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get status => text()();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('NotStarted', 'InProgress', 'Completed', "
        "'Deferred'))",
  ];
}

@DataClassName.custom(name: 'ChecklistItemRecord', implementing: [SyncedRecord])
class ChecklistItems extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'checklist_item';

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get content => text().named('text')();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer().withDefault(const Constant(0))();
}

@DataClassName.custom(name: 'ContextRecord', implementing: [SyncedRecord])
class Contexts extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'context';

  TextColumn get name => text()();
}

@DataClassName('TaskContextRecord')
class TaskContexts extends Table with SyncColumns {
  @override
  String get tableName => 'task_context';

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get contextId =>
      text().references(Contexts, #id, onDelete: KeyAction.cascade)();
  TextColumn get ownerId => text().references(UserAccounts, #id)();

  @override
  Set<Column> get primaryKey => {taskId, contextId};
}

@DataClassName.custom(name: 'InboxItemRecord', implementing: [SyncedRecord])
class InboxItems extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'inbox_item';

  TextColumn get content => text().named('text')();
  TextColumn get capturedOn => text().map(const UtcDateTimeConverter())();
  BoolColumn get processed => boolean().withDefault(const Constant(false))();
}

@DataClassName.custom(
  name: 'DeadlineRepresentationRecord',
  implementing: [SyncedRecord],
)
class DeadlineRepresentations extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'deadline_representation';

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get dueDateTime => text().map(const UtcDateTimeConverter())();
  TextColumn get externalId => text()();
  TextColumn get lastSynchronized => text().map(const UtcDateTimeConverter())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {taskId},
  ];
}

@DataClassName.custom(
  name: 'TimeSpentEntryRecord',
  implementing: [SyncedRecord],
)
class TimeSpentEntries extends Table with SyncColumns, SyncedTable {
  @override
  String get tableName => 'time_spent_entry';

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text().map(const DateConverter())();
  IntColumn get durationMinutes => integer()();

  @override
  List<String> get customConstraints => ['CHECK (duration_minutes > 0)'];
}

/// Client-only: appointments never leave the device (DG-2, DG-8).
@DataClassName('AppointmentRecord')
class Appointments extends Table {
  @override
  String get tableName => 'appointment';

  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  TextColumn get externalId => text().nullable()();
  TextColumn get calendarId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get start => text().map(const UtcDateTimeConverter())();
  TextColumn get end => text().map(const UtcDateTimeConverter())();
  TextColumn get location => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get pendingChange =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

/// Client-only: the outbox, accessed through `ChangeLog`.
@DataClassName('ChangeLogRow')
class ChangeLogRows extends Table {
  @override
  String get tableName => 'change_log';

  IntColumn get seq => integer().autoIncrement()();
  TextColumn get changeId => text().unique()();
  TextColumn get changedTable => text().named('table_name')();
  TextColumn get recordId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  IntColumn get baseVersion => integer()();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();

  @override
  List<String> get customConstraints => [
    "CHECK (operation IN ('UPSERT', 'DELETE'))",
  ];
}

/// Client-only: a single row, created together with the schema.
@DataClassName('SyncStateRecord')
class SyncStates extends Table {
  @override
  String get tableName => 'sync_state';

  IntColumn get id => integer()();
  IntColumn get lastServerVersion => integer().withDefault(const Constant(0))();
  TextColumn get lastSyncAt =>
      text().map(const UtcDateTimeConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}
