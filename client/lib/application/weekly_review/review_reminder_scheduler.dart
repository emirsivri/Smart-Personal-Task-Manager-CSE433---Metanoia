import 'package:sptm_client/application/weekly_review/review_schedule.dart';
import 'package:sptm_client/infrastructure/platform_services/platform_services.dart';

/// Decides when to remind the user of the Weekly Review (FR-8).
///
/// All calculations use the time zone of the device.
class ReviewReminderScheduler {
  const ReviewReminderScheduler(
    this._notifications, {
    this._clock = DateTime.now,
  });

  static const notificationId = 'weekly-review';

  final NotificationScheduler _notifications;
  final DateTime Function() _clock;

  /// The last scheduled time that is not after [now].
  DateTime mostRecentSlot(ReviewSchedule schedule, DateTime now) {
    final local = now.toLocal();
    final daysSince = (local.weekday - schedule.day.weekday) % 7;
    final slot = _slotOn(schedule, local, -daysSince);
    return slot.isAfter(local)
        ? _slotOn(schedule, local, -daysSince - 7)
        : slot;
  }

  /// The first scheduled time after [now].
  DateTime nextSlot(ReviewSchedule schedule, DateTime now) {
    final local = now.toLocal();
    final daysUntil = (schedule.day.weekday - local.weekday) % 7;
    final slot = _slotOn(schedule, local, daysUntil);
    return slot.isAfter(local) ? slot : _slotOn(schedule, local, daysUntil + 7);
  }

  /// Whether no review was finished since the most recent slot. Postponing a
  /// review therefore keeps the reminder (UC-7 1a).
  bool isReminderDue(ReviewSchedule schedule, DateTime now) {
    final lastReviewAt = schedule.lastReviewAt;
    return schedule.reminderEnabled &&
        (lastReviewAt == null ||
            lastReviewAt.toLocal().isBefore(mostRecentSlot(schedule, now)));
  }

  /// Schedules the notification for the next slot, or cancels it if the
  /// reminder is disabled.
  Future<void> scheduleNext(ReviewSchedule schedule) => schedule.reminderEnabled
      ? _notifications.schedule(
          notificationId,
          nextSlot(schedule, _clock()),
          'It is time for your Weekly Review.',
        )
      : cancel();

  Future<void> cancel() => _notifications.cancel(notificationId);

  /// Counts calendar days, which do not always last 24 hours.
  static DateTime _slotOn(ReviewSchedule schedule, DateTime day, int offset) =>
      DateTime(
        day.year,
        day.month,
        day.day + offset,
        schedule.hour,
        schedule.minute,
      );
}
