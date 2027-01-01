import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';

/// Observer of `AuthService`.
abstract interface class AuthChangedListener {
  /// The user has signed in or out, or the synchronization status has changed.
  void onAuthChanged();

  /// Changes of other devices may have arrived.
  void onSyncCompleted(SyncResult result);
}
