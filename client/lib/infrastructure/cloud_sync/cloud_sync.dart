/// Infrastructure layer: `CloudSync` subsystem: `SyncEngine` and `ApiClient`.
///
/// Allowed dependencies: `LocalStorage`, `PlatformServices`
/// (`SecureKeyStore`), ServerAPI over HTTPS.
/// Never calls the Application or Presentation layers.
library;

export 'api_client.dart';
export 'api_exceptions.dart';
export 'connectivity_monitor.dart';
export 'record_conflict_resolver.dart';
export 'sync_engine.dart';
export 'sync_status.dart';
