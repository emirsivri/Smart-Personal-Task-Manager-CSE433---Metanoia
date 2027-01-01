import 'package:sptm_client/application/account_management/account_management.dart';

/// When a user reviews their week. The day and time are in the time zone of the
/// device.
class ReviewSchedule {
  const ReviewSchedule({
    required this.day,
    required this.hour,
    required this.minute,
    required this.reminderEnabled,
    required this.lastReviewAt,
  });

  final DayOfWeek day;

  /// From 0 to 23.
  final int hour;

  /// From 0 to 59.
  final int minute;
  final bool reminderEnabled;

  /// In UTC, or null if the user has never finished a review.
  final DateTime? lastReviewAt;
}
