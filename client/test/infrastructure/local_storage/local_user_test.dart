import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart' as records;

void main() {
  late LocalDatabase database;

  setUp(() => database = LocalDatabase.inMemory());
  tearDown(() => database.close());

  test('creates one local user and keeps it', () async {
    final id = await ensureLocalUser(database);

    expect(await ensureLocalUser(database), id);
    final user = await database.select(database.userAccounts).getSingle();
    expect(user.id, id);
    // The placeholder must never be sent to the server.
    expect(await ChangeLog(database).pending(), isEmpty);
  });

  test('uses an existing account', () async {
    await records.insertUser(database);

    expect(await ensureLocalUser(database), records.ownerId);
  });
}
