import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  // Plain SQLite ignores this pragma and returns no rows, so this catches a
  // build that silently falls back to an unencrypted library (DG-2).
  test('the bundled SQLite library is SQLCipher', () {
    final database = sqlite3.openInMemory();
    addTearDown(database.close);

    expect(database.select('PRAGMA cipher_version'), isNotEmpty);
  });
}
