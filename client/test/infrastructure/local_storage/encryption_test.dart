import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/in_memory_secure_key_store.dart';
import '../../support/records.dart';

void main() {
  const secretTitle = 'PLAINTEXT-MARKER-call-the-doctor';

  late Directory directory;
  late File file;
  late InMemorySecureKeyStore keyStore;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('sptm_encryption_test');
    file = File(p.join(directory.path, 'sptm.db'));
    keyStore = InMemorySecureKeyStore();
  });

  tearDown(() => directory.delete(recursive: true));

  Future<LocalDatabase> open() =>
      LocalDatabase.open(file: file, keyStore: keyStore);

  /// The bytes of the database and of its WAL files, one char per byte.
  String rawContents() => directory
      .listSync()
      .whereType<File>()
      .map((file) => latin1.decode(file.readAsBytesSync()))
      .join();

  Future<void> createDatabaseWithTask() async {
    final database = await open();
    await insertUserAndMission(database);
    await TaskRepository(
      database,
      ChangeLog(database),
    ).save(task('t1', title: secretTitle));
    expect(rawContents(), isNot(contains(secretTitle)));
    await database.close();
  }

  final throwsUnavailable = throwsA(isA<LocalDatabaseUnavailableException>());

  test('generates a random 256-bit key on first use and keeps it', () async {
    await createDatabaseWithTask();
    final key = await keyStore.get(LocalDatabase.encryptionKeyName);
    expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));

    await (await open()).close();
    expect(await keyStore.get(LocalDatabase.encryptionKeyName), key);
  });

  test('keeps plaintext off the disk and reads back with the key', () async {
    await createDatabaseWithTask();

    expect(file.lengthSync(), greaterThan(0));
    expect(rawContents(), isNot(contains(secretTitle)));
    expect(rawContents(), isNot(contains('SQLite format 3')));

    final reopened = await open();
    addTearDown(reopened.close);
    final stored = await TaskRepository(
      reopened,
      ChangeLog(reopened),
    ).findById('t1');
    expect(stored?.title, secretTitle);
  });

  test('uses SQLCipher, WAL and foreign keys', () async {
    final database = await open();
    addTearDown(database.close);

    Future<Object?> pragma(String name) async =>
        (await database.customSelect('PRAGMA $name').getSingle())
            .data
            .values
            .single;

    expect(await pragma('cipher_version'), isNotEmpty);
    expect(await pragma('journal_mode'), 'wal');
    expect(await pragma('foreign_keys'), 1);
  });

  test('refuses a wrong key and leaves the file intact', () async {
    await createDatabaseWithTask();
    final rightKey = await keyStore.get(LocalDatabase.encryptionKeyName);

    await keyStore.put(LocalDatabase.encryptionKeyName, 'ab' * 32);
    await expectLater(open(), throwsUnavailable);

    await keyStore.put(LocalDatabase.encryptionKeyName, rightKey!);
    await (await open()).close();
  });

  test('does not replace a lost key', () async {
    await createDatabaseWithTask();
    await keyStore.delete(LocalDatabase.encryptionKeyName);

    await expectLater(open(), throwsUnavailable);
    expect(await keyStore.get(LocalDatabase.encryptionKeyName), isNull);
  });

  test('reports a damaged file', () async {
    await createDatabaseWithTask();
    file.writeAsBytesSync(List.filled(8192, 7));

    await expectLater(open(), throwsUnavailable);
  });
}
