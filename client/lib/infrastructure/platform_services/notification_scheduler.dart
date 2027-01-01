/// Shows notifications of the operating system, also while the app is closed.
abstract interface class NotificationScheduler {
  /// Shows [message] at [at]. Replaces the notification with the same [id].
  Future<void> schedule(String id, DateTime at, String message);

  /// Does nothing if there is no such notification.
  Future<void> cancel(String id);
}

/// Used until notifications are supported. The app still shows its reminders on
/// the Dashboard.
class NoOpNotificationScheduler implements NotificationScheduler {
  const NoOpNotificationScheduler();

  @override
  Future<void> schedule(String id, DateTime at, String message) async {}

  @override
  Future<void> cancel(String id) async {}
}
