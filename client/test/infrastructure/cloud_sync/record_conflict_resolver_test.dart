import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';

void main() {
  const resolver = RecordConflictResolver();
  final noon = DateTime.utc(2026, 12, 1, 12);

  for (final (name, localOffset, winner) in [
    ('a later local change wins', 1, ConflictWinner.local),
    ('a later remote change wins', -1, ConflictWinner.remote),
    ('the server wins a tie', 0, ConflictWinner.remote),
  ]) {
    test(name, () {
      expect(
        resolver.resolve(
          localUpdatedAt: noon.add(Duration(milliseconds: localOffset)),
          remoteUpdatedAt: noon,
        ),
        winner,
      );
    });
  }

  test('compares instants, whatever their time zone', () {
    expect(
      resolver.resolve(localUpdatedAt: noon.toLocal(), remoteUpdatedAt: noon),
      ConflictWinner.remote,
    );
  });
}
