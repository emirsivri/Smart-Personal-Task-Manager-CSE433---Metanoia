import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
// The only way to see which error the background isolate reported.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sptm_client/infrastructure/local_storage/change_log.dart';
import 'package:sptm_client/infrastructure/local_storage/converters.dart';
import 'package:sptm_client/infrastructure/local_storage/remote_change_applier.dart';
import 'package:sptm_client/infrastructure/local_storage/tables.dart';
import 'package:sptm_client/infrastructure/platform_services/secure_key_store.dart';
import 'package:sqlite3/sqlite3.dart' show Database, SqliteException;

part 'local_database.g.dart';

/// The encrypted database exists but cannot be read: its key is missing or
/// wrong, or the file is damaged. The client enters `Recovering` on this.
class LocalDatabaseUnavailableException implements Exception {
  const LocalDatabaseUnavailableException(this.message);

  final String message;

  @override
  String toString() => 'LocalDatabaseUnavailableException: $message';
}

/// One row received from `GET /sync/pull`.
class RemoteChange {
  const RemoteChange({
    required this.tableName,
    required this.version,
    required this.deleted,
    required this.updatedAt,
    required this.payload,
  });

  final String tableName;
  final int version;
  final bool deleted;
  final DateTime updatedAt;

  /// The complete row, keyed by SQL column name.
  final Map<String, dynamic> payload;

  /// Whether the user would miss something if this replaces [local].
  bool discardsContentOf(ChangeLogEntry local) {
    // It only points to the current version, and all versions are kept.
    if (local.tableName == 'mission_statement') {
      return false;
    }
    const metadata = {'owner_id', 'updated_at', 'version', 'deleted'};
    return (local.operation == ChangeOperation.delete) != deleted ||
        local.payload.entries.any(
          (entry) =>
              !metadata.contains(entry.key) &&
              entry.value != payload[entry.key],
        );
  }
}

/// Whether a local change of a record that was made at the first instant wins
/// over the change on the server that was made at the second one.
typedef LocalWins = bool Function(DateTime local, DateTime remote);

/// An unsent change that was replaced by a newer one from another device.
class DiscardedChange {
  const DiscardedChange({required this.local, required this.remoteUpdatedAt});

  final ChangeLogEntry local;
  final DateTime remoteUpdatedAt;
}

/// The outcome of [LocalDatabase.applyRemote].
class AppliedChanges {
  const AppliedChanges({required this.discarded, required this.needsPush});

  final List<DiscardedChange> discarded;

  /// Whether the outbox has changes that only now can be accepted or that result
  /// from merging.
  final bool needsPush;
}

/// The client's SQLite database, encrypted with SQLCipher.
///
/// The SDD operation `transaction` is inherited from Drift, and `migrate` is
/// realized by [migration], which Drift runs when the database is opened.
@DriftDatabase(
  tables: [
    UserAccounts,
    MissionStatements,
    MissionStatementVersions,
    FocusAreas,
    Tasks,
    Subtasks,
    ChecklistItems,
    Contexts,
    TaskContexts,
    InboxItems,
    DeadlineRepresentations,
    TimeSpentEntries,
    Appointments,
    ChangeLogRows,
    SyncStates,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase._(super.executor);

  /// Opens an unencrypted in-memory database for tests.
  factory LocalDatabase.inMemory() => LocalDatabase._(NativeDatabase.memory());

  /// Opens the encrypted database in [file], creating it on first use.
  ///
  /// Throws a [LocalDatabaseUnavailableException] when an existing file cannot
  /// be decrypted. The file and the stored key are left untouched in that case.
  static Future<LocalDatabase> open({
    required File file,
    required SecureKeyStore keyStore,
  }) async {
    final key = await _loadOrCreateKey(file, keyStore);
    await file.parent.create(recursive: true);

    final database = LocalDatabase._(
      NativeDatabase.createInBackground(file, setup: _encryptionSetup(key)),
    );
    try {
      // Drift opens lazily; force it here so that failures surface to callers.
      await database.customSelect('SELECT 1').get();
      return database;
    } on Object catch (error) {
      await database.close();
      final cause = error is DriftRemoteException ? error.remoteCause : error;
      if (cause is SqliteException && _isUnreadable(cause)) {
        throw const LocalDatabaseUnavailableException(
          'The database file is damaged or its encryption key is wrong.',
        );
      }
      rethrow;
    }
  }

  /// Name of the database key in the [SecureKeyStore].
  static const encryptionKeyName = 'sptm.local_database.key';

  /// Tables whose changes may be exchanged with the Sync Server.
  static const synchronizedTables = {
    'user_account',
    'mission_statement',
    'mission_statement_version',
    'focus_area',
    'task',
    'subtask',
    'checklist_item',
    'context',
    'task_context',
    'inbox_item',
    'deadline_representation',
    'time_spent_entry',
  };

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await into(syncStates).insert(const SyncStatesCompanion(id: Value(1)));
    },
    // Add one step per schema version here. Failing beats running against a
    // schema that this build does not know.
    onUpgrade: (migrator, from, to) async =>
        throw UnsupportedError('No migration from schema $from to $to.'),
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// How far this device is synchronized.
  Future<SyncStateRecord> getSyncState() => select(syncStates).getSingle();

  /// Stores [changes] of the server and advances the sync position, all in one
  /// transaction.
  ///
  /// [localWins] decides about records that also have unsent changes. By
  /// default, the server wins. Mission Statement versions with the same number
  /// are all kept, and Contexts with the same name are merged (SDD 3.6.1).
  ///
  /// If [isSnapshot], the changes are all records that exist on the server, and
  /// this device removes its others. Appointments are never touched.
  Future<AppliedChanges> applyRemote(
    List<RemoteChange> changes, {
    required int serverVersion,
    required DateTime syncedAt,
    LocalWins localWins = _serverWins,
    bool isSnapshot = false,
  }) => transaction(() async {
    // A pull is ordered by version, so children can precede their parents.
    await customStatement('PRAGMA defer_foreign_keys = ON');
    final applied = await RemoteChangeApplier(
      this,
      now: syncedAt,
      localWins: localWins,
    ).apply(changes, isSnapshot: isSnapshot);
    await update(syncStates).write(
      SyncStatesCompanion(
        lastServerVersion: Value(serverVersion),
        lastSyncAt: Value(syncedAt),
      ),
    );
    // The applier partly uses plain SQL, which Drift does not see.
    markTablesUpdated(allTables);
    return applied;
  });

  static bool _serverWins(DateTime local, DateTime remote) => false;

  /// Replaces the row of [change]. Only for [applyRemote], which takes care of
  /// conflicts.
  Future<void> writeRemoteChange(RemoteChange change) {
    final json = {
      ...change.payload,
      'version': change.version,
      'deleted': change.deleted,
      'updated_at': const UtcDateTimeConverter().toSql(change.updatedAt),
    };
    // toCompanion(false) writes nulls explicitly, so cleared fields are cleared.
    return switch (change.tableName) {
      'user_account' => into(userAccounts).insertOnConflictUpdate(
        UserAccountRecord.fromJson(json).toCompanion(false),
      ),
      'mission_statement' => into(missionStatements).insertOnConflictUpdate(
        MissionStatementRecord.fromJson(json).toCompanion(false),
      ),
      'mission_statement_version' =>
        into(missionStatementVersions).insertOnConflictUpdate(
          MissionStatementVersionRecord.fromJson(json).toCompanion(false),
        ),
      'focus_area' => into(focusAreas).insertOnConflictUpdate(
        FocusAreaRecord.fromJson(json).toCompanion(false),
      ),
      'task' => into(
        tasks,
      ).insertOnConflictUpdate(TaskRecord.fromJson(json).toCompanion(false)),
      'subtask' => into(
        subtasks,
      ).insertOnConflictUpdate(SubtaskRecord.fromJson(json).toCompanion(false)),
      'checklist_item' => into(checklistItems).insertOnConflictUpdate(
        ChecklistItemRecord.fromJson(json).toCompanion(false),
      ),
      'context' => into(
        contexts,
      ).insertOnConflictUpdate(ContextRecord.fromJson(json).toCompanion(false)),
      'task_context' => into(taskContexts).insertOnConflictUpdate(
        TaskContextRecord.fromJson(json).toCompanion(false),
      ),
      'inbox_item' => into(inboxItems).insertOnConflictUpdate(
        InboxItemRecord.fromJson(json).toCompanion(false),
      ),
      'deadline_representation' =>
        into(deadlineRepresentations).insertOnConflictUpdate(
          DeadlineRepresentationRecord.fromJson(json).toCompanion(false),
        ),
      'time_spent_entry' => into(timeSpentEntries).insertOnConflictUpdate(
        TimeSpentEntryRecord.fromJson(json).toCompanion(false),
      ),
      _ => throw ArgumentError.value(
        change.tableName,
        'tableName',
        'Not a synchronized table',
      ),
    };
  }
}

Future<String> _loadOrCreateKey(File file, SecureKeyStore keyStore) async {
  const name = LocalDatabase.encryptionKeyName;
  final existing = await keyStore.get(name);
  if (existing != null) {
    return existing;
  }
  if (file.existsSync()) {
    throw const LocalDatabaseUnavailableException(
      'The encryption key of the existing database is missing.',
    );
  }

  final random = Random.secure();
  final key = [
    for (var i = 0; i < 32; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
  await keyStore.put(name, key);
  // Some platforms drop writes silently, which would make the data unreadable
  // after a restart. Better to find out before anything is stored.
  if (await keyStore.get(name) != key) {
    throw StateError('The secure key store did not keep the database key.');
  }
  return key;
}

/// Runs in the background isolate, so it may only capture the [key].
void Function(Database) _encryptionSetup(String key) {
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
    throw const LocalDatabaseUnavailableException(
      'The stored encryption key is malformed.',
    );
  }
  return (database) {
    if (database.select('PRAGMA cipher_version').isEmpty) {
      throw StateError('SQLCipher is not available; refusing to open.');
    }
    database
      ..execute('PRAGMA key = "x\'$key\'"')
      // The first read is what verifies the key.
      ..select('SELECT count(*) FROM sqlite_master')
      ..execute('PRAGMA journal_mode = WAL');
  };
}

/// SQLITE_CORRUPT (11) and SQLITE_NOTADB (26).
bool _isUnreadable(SqliteException error) =>
    error.resultCode == 11 || error.resultCode == 26;
