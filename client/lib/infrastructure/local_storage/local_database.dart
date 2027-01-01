import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
// The only way to see which error the background isolate reported.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sptm_client/infrastructure/local_storage/converters.dart';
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

  /// Stores [changes] pulled from the server and advances the sync position,
  /// all in one transaction and without writing to the outbox.
  ///
  /// Callers resolve conflicts with pending local changes beforehand.
  Future<void> applyRemote(
    List<RemoteChange> changes, {
    required int serverVersion,
    required DateTime syncedAt,
  }) => transaction(() async {
    // A pull is ordered by version, so children can precede their parents.
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final change in changes) {
      await _applyRemoteChange(change);
    }
    await update(syncStates).write(
      SyncStatesCompanion(
        lastServerVersion: Value(serverVersion),
        lastSyncAt: Value(syncedAt),
      ),
    );
  });

  Future<void> _applyRemoteChange(RemoteChange change) {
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
