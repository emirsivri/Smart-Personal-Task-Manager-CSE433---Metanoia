import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/change_log.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/local_user.dart';

/// Makes the account with [id] the owner of this database.
///
/// Everything that was created offline under the placeholder account now belongs
/// to it and will be pushed. If the account already owns the data, only its name
/// and sign-in method are updated.
///
/// Throws a [StateError] if the data belongs to another account.
Future<void> migrateLocalUserToAccount(
  LocalDatabase database, {
  required String id,
  required String name,
  required String email,
  required String authProvider,
}) => database.transaction(() async {
  await ensureLocalUser(database);
  final accounts = database.userAccounts;
  final local = await database.select(accounts).getSingle();
  if (local.id != id && local.email != localUserEmail) {
    throw StateError('The data belongs to another account.');
  }
  final account = local.copyWith(
    id: id,
    name: name,
    email: email,
    authProvider: authProvider,
  );
  if (local.id == id) {
    await database.update(accounts).replace(account);
    return;
  }
  await database.customStatement('PRAGMA defer_foreign_keys = ON');
  await database.into(accounts).insert(account);
  await _changeOwner(database, from: local.id, to: id);
  await (database.delete(
    accounts,
  )..where((row) => row.id.equals(local.id))).go();
  if (_hasReviewSettings(account)) {
    await ChangeLog(database).record(
      ChangeLogEntry(
        tableName: accounts.actualTableName,
        recordId: id,
        operation: ChangeOperation.upsert,
        payload: account.toJson(),
        baseVersion: 0,
        // Settings that were changed later on another device win.
        createdAt: account.updatedAt,
      ),
    );
  }
});

/// Deletes everything that belongs to the user, including Appointments and
/// unsent changes.
Future<void> wipeUserData(LocalDatabase database) =>
    database.transaction(() async {
      await database.customStatement('PRAGMA defer_foreign_keys = ON');
      // Tasks restrict the deletion of Focus Areas.
      await database.delete(database.tasks).go();
      for (final table in [
        for (final name in LocalDatabase.synchronizedTables)
          if (name != 'user_account') name,
        'user_account',
        'appointment',
        'change_log',
      ]) {
        await database.customStatement('DELETE FROM $table');
      }
      await database
          .update(database.syncStates)
          .write(
            const SyncStatesCompanion(
              lastServerVersion: Value(0),
              lastSyncAt: Value(null),
            ),
          );
    });

/// The Mission Statement shares its id with its owner, so all references to it
/// change as well, also in the outbox.
Future<void> _changeOwner(
  LocalDatabase database, {
  required String from,
  required String to,
}) async {
  await database.customStatement(
    'UPDATE mission_statement SET id = ?1, owner_id = ?1 WHERE owner_id = ?2',
    [to, from],
  );
  for (final table in const [
    'mission_statement_version',
    'focus_area',
    'task',
  ]) {
    await database.customStatement(
      'UPDATE $table SET mission_statement_id = ?1 '
      'WHERE mission_statement_id = ?2',
      [to, from],
    );
  }
  for (final table in [
    for (final name in LocalDatabase.synchronizedTables)
      if (name != 'user_account' && name != 'mission_statement') name,
    'appointment',
  ]) {
    await database.customStatement(
      'UPDATE $table SET owner_id = ?1 WHERE owner_id = ?2',
      [to, from],
    );
  }
  final changes = database.changeLogRows;
  for (final change in await database.select(changes).get()) {
    final payload = jsonDecode(change.payload) as Map<String, dynamic>;
    await (database.update(
      changes,
    )..where((row) => row.seq.equals(change.seq))).write(
      ChangeLogRowsCompanion(
        recordId: Value(change.recordId == from ? to : change.recordId),
        // Ids are unique, so no other value can be equal to it.
        payload: Value(
          jsonEncode({
            for (final MapEntry(:key, :value) in payload.entries)
              key: value == from ? to : value,
          }),
        ),
      ),
    );
  }
}

/// Whether the user has changed the defaults or finished a review.
bool _hasReviewSettings(UserAccountRecord account) =>
    account.weeklyReviewDay != 'Sunday' ||
    account.weeklyReviewTime != '19:00' ||
    !account.reviewReminderEnabled ||
    account.lastReviewAt != null;
