/// Lets views follow the Weekly Review and its reminder.
abstract interface class WeeklyReviewChangedListener {
  /// Called after the active session or the ReviewSchedule changed.
  void onWeeklyReviewChanged();
}
