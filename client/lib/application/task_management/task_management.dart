/// Application layer: `TaskManagement` subsystem, facade `TaskManager`.
///
/// Allowed dependencies: `MissionManagement`, `LocalStorage`,
/// `PlatformServices` (`NotificationScheduler`).
///
/// Never depends on any other Application subsystem; they subscribe through
/// `TaskChangedListener`.
library;
