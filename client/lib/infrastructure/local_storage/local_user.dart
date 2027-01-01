import 'package:sptm_client/infrastructure/local_storage/local_database.dart';
import 'package:uuid/uuid.dart';

/// The email address of the placeholder account. Its reserved domain can never
/// belong to a real account.
const localUserEmail = 'local@sptm.invalid';

/// Returns the id of the user who owns the data in [database], creating the
/// account on first use, so that the app works offline without registering.
///
/// The placeholder account is not written to the outbox: the server must never
/// receive it. `migrateLocalUserToAccount` replaces it at the first login.
Future<String> ensureLocalUser(
  LocalDatabase database, {
  DateTime Function() clock = DateTime.now,
}) => database.transaction(() async {
  final existing = await database
      .select(database.userAccounts)
      .getSingleOrNull();
  if (existing != null) {
    return existing.id;
  }
  final id = const Uuid().v4();
  await database
      .into(database.userAccounts)
      .insert(
        UserAccountsCompanion.insert(
          id: id,
          name: 'Local user',
          email: localUserEmail,
          authProvider: 'LOCAL',
          updatedAt: clock(),
        ),
      );
  return id;
});
