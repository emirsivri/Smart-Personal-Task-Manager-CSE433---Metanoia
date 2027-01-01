/// Application layer: `AccountManagement` subsystem, facade `AuthService`.
///
/// Allowed dependencies: `LocalStorage`, `CloudSync`, `PlatformServices`
/// (`SecureKeyStore`).
///
/// The only Application subsystem allowed to call `CloudSync`.
library;

// What `AuthService` tells about synchronization, for the views.
export 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart'
    show SyncConflictNotice, SyncResult, SyncState, SyncStatus;

export 'auth_changed_listener.dart';
export 'auth_exceptions.dart';
export 'auth_service.dart';
export 'client_lifecycle_state.dart';
export 'day_of_week.dart';
export 'session.dart';
export 'user.dart';
