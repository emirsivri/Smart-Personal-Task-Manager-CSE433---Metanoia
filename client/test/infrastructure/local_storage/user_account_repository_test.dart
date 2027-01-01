import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

void main() {
  final now = DateTime.utc(2026, 12, 31, 12);
  late LocalDatabase database;
  late ChangeLog changeLog;
  late UserAccountRepository accounts;

  setUp(() {
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    accounts = UserAccountRepository(database, changeLog, clock: () => now);
  });

  tearDown(() => database.close());

  test('changes only the given settings and logs the account', () async {
    await insertUser(database);
    await accounts.updateWeeklyReview(ownerId, weeklyReviewDay: 'Friday');
    final stored = await accounts.updateWeeklyReview(
      ownerId,
      lastReviewAt: now,
    );

    expect(await accounts.findById(ownerId), stored);
    expect(stored.weeklyReviewDay, 'Friday');
    expect(stored.weeklyReviewTime, '19:00');
    expect(stored.reviewReminderEnabled, isTrue);
    expect(stored.lastReviewAt, now);
    expect(stored.updatedAt, now);
    final changes = await changeLog.pending();
    expect(changes, hasLength(2));
    expect(changes.last.payload, stored.toJson());
  });

  test('never logs the placeholder account', () async {
    final id = await ensureLocalUser(database);
    final stored = await accounts.updateWeeklyReview(
      id,
      reviewReminderEnabled: false,
    );

    expect(stored.reviewReminderEnabled, isFalse);
    expect(await changeLog.pending(), isEmpty);
  });

  test('a change that cannot be logged is undone', () async {
    await insertUser(database);
    await database.customStatement(
      'CREATE TRIGGER broken BEFORE INSERT ON change_log '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );

    await expectLater(
      accounts.updateWeeklyReview(ownerId, weeklyReviewDay: 'Friday'),
      throwsA(anything),
    );
    expect((await accounts.findById(ownerId))!.weeklyReviewDay, 'Sunday');
  });

  test('rejects unknown accounts', () async {
    expect(await accounts.findById('unknown'), isNull);
    await expectLater(
      accounts.updateWeeklyReview('unknown', weeklyReviewDay: 'Friday'),
      throwsStateError,
    );
  });
}
