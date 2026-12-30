/// Infrastructure layer: `LocalStorage` subsystem: encrypted database, outbox and
/// repositories (`LocalDatabase`, `ChangeLog`, `Repository<T>`).
///
/// Allowed dependencies: `PlatformServices` (`SecureKeyStore`).
/// Never calls the Application or Presentation layers.
library;
