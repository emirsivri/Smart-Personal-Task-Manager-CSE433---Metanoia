import 'package:sptm_client/application/account_management/day_of_week.dart';

/// The person who is signed in, with their Weekly Review settings.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.weeklyReviewDay,
    required this.weeklyReviewTime,
    required this.reviewReminderEnabled,
    required this.lastReviewAt,
  });

  final String id;
  final String name;
  final String email;
  final DayOfWeek weeklyReviewDay;

  /// Such as `19:00`, in the time zone of the device.
  final String weeklyReviewTime;
  final bool reviewReminderEnabled;
  final DateTime? lastReviewAt;
}
