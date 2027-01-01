import 'package:drift/drift.dart';
import 'package:sptm_client/infrastructure/local_storage/change_log.dart';
import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:sptm_client/infrastructure/local_storage/local_user.dart';
import 'package:sptm_client/infrastructure/local_storage/user_data.dart'
    as user_data;

/// Stores whose data this device holds, and their Weekly Review settings.
class UserAccountRepository {
  UserAccountRepository(
    this._database,
    this._changeLog, {
    this._clock = DateTime.now,
  });

  final LocalDatabase _database;
  final ChangeLog _changeLog;
  final DateTime Function() _clock;

  /// Returns null if there is no such account.
  Future<UserAccountRecord?> findById(String id) =>
      (_database.select(_database.userAccounts)
            ..where((row) => row.id.equals(id) & row.deleted.equals(false)))
          .getSingleOrNull();

  /// Returns the owner of the data on this device, which is a placeholder until
  /// the first login.
  Future<UserAccountRecord> getOwner() async {
    final id = await ensureLocalUser(_database, clock: _clock);
    return (await findById(id))!;
  }

  /// See [user_data.migrateLocalUserToAccount].
  Future<void> migrateLocalUserToAccount({
    required String id,
    required String name,
    required String email,
    required String authProvider,
  }) => user_data.migrateLocalUserToAccount(
    _database,
    id: id,
    name: name,
    email: email,
    authProvider: authProvider,
  );

  /// See [user_data.wipeUserData].
  Future<void> wipeUserData() => user_data.wipeUserData(_database);

  /// Changes the settings that are not null and returns the stored account.
  ///
  /// The change is logged in the same transaction, unless the account is the
  /// offline placeholder, which the server must never receive.
  ///
  /// Throws a [StateError] if there is no such account.
  Future<UserAccountRecord> updateWeeklyReview(
    String id, {
    String? weeklyReviewDay,
    String? weeklyReviewTime,
    bool? reviewReminderEnabled,
    DateTime? lastReviewAt,
  }) => _database.transaction(requireNew: true, () async {
    final now = _clock();
    await (_database.update(
      _database.userAccounts,
    )..where((row) => row.id.equals(id) & row.deleted.equals(false))).write(
      UserAccountsCompanion(
        weeklyReviewDay: Value.absentIfNull(weeklyReviewDay),
        weeklyReviewTime: Value.absentIfNull(weeklyReviewTime),
        reviewReminderEnabled: Value.absentIfNull(reviewReminderEnabled),
        lastReviewAt: Value.absentIfNull(lastReviewAt),
        updatedAt: Value(now),
      ),
    );
    final stored = await findById(id);
    if (stored == null) {
      throw StateError('There is no user account $id.');
    }
    if (stored.email != localUserEmail) {
      await _changeLog.record(
        ChangeLogEntry(
          tableName: _database.userAccounts.actualTableName,
          recordId: id,
          operation: ChangeOperation.upsert,
          payload: stored.toJson(),
          baseVersion: stored.version,
          createdAt: now,
        ),
      );
    }
    return stored;
  });
}
