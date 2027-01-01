import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/review_reminder_scheduler.dart';
import 'package:sptm_client/application/weekly_review/review_schedule.dart';
import 'package:sptm_client/application/weekly_review/review_step.dart';
import 'package:sptm_client/application/weekly_review/weekly_review_changed_listener.dart';
import 'package:sptm_client/application/weekly_review/weekly_review_exceptions.dart';
import 'package:sptm_client/application/weekly_review/weekly_review_session.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

/// Facade of `WeeklyReview`: guides one user through the Weekly Review and
/// reminds them of it (FR-8, UC-7).
///
/// The steps only collect what the other facades know. Changes to tasks,
/// InboxItems and the Mission Statement are made through those facades.
class WeeklyReviewService {
  WeeklyReviewService({
    required this._ownerId,
    required this._gtd,
    required this._tasks,
    required this._progress,
    required this._missions,
    required this._accounts,
    required this._reminders,
    this._clock = DateTime.now,
  });

  final String _ownerId;
  final GTDService _gtd;
  final TaskManager _tasks;
  final ProgressService _progress;
  final MissionManager _missions;
  final UserAccountRepository _accounts;
  final ReviewReminderScheduler _reminders;
  final DateTime Function() _clock;
  final _listeners = <WeeklyReviewChangedListener>{};
  WeeklyReviewSession? _session;

  void subscribe(WeeklyReviewChangedListener listener) =>
      _listeners.add(listener);

  void unsubscribe(WeeklyReviewChangedListener listener) =>
      _listeners.remove(listener);

  /// The review in progress. It is lost when the app is closed.
  WeeklyReviewSession? get activeSession => _session;

  /// Starts a review, or returns the one in progress.
  Future<WeeklyReviewSession> startReview() async {
    if (_session case final session?) {
      return session;
    }
    final session = WeeklyReviewSession(startedAt: _clock().toUtc());
    _session = session;
    _notify();
    return session;
  }

  /// Marks [step] as done and continues with the next one. Completing a step
  /// again changes nothing.
  ///
  /// Throws [NoActiveReviewSessionException] without a review in progress, and
  /// [WeeklyReviewValidationException] if an earlier step is not done yet.
  Future<WeeklyReviewSession> completeStep(ReviewStep step) async {
    final session = _requireSession();
    if (session.completedSteps.contains(step)) {
      return session;
    }
    if (step != session.currentStep) {
      throw const WeeklyReviewValidationException(
        'Complete the earlier steps of the Weekly Review first.',
      );
    }
    final updated = WeeklyReviewSession(
      startedAt: session.startedAt,
      currentStep: step == ReviewStep.values.last
          ? step
          : ReviewStep.values[step.index + 1],
      completedSteps: Set.unmodifiable({...session.completedSteps, step}),
    );
    _session = updated;
    _notify();
    return updated;
  }

  /// Ends the review in progress, if any, without counting it. The reminder
  /// stays due until a review is finished (UC-7 1a).
  Future<void> postponeReview() async {
    _session = null;
    _notify();
  }

  /// Completes the last step and the review, so that the next reminder is that
  /// of the following slot.
  ///
  /// Throws [NoActiveReviewSessionException] without a review in progress, and
  /// [WeeklyReviewValidationException] before the last step is reached.
  Future<WeeklyReviewSession> finishReview() async {
    final session = _requireSession();
    if (session.currentStep != ReviewStep.values.last) {
      throw const WeeklyReviewValidationException(
        'Complete all steps before finishing the Weekly Review.',
      );
    }
    final account = await _accounts.updateWeeklyReview(
      _ownerId,
      lastReviewAt: _clock().toUtc(),
    );
    _session = null;
    _notify();
    await _reminders.scheduleNext(_toSchedule(account));
    return WeeklyReviewSession(
      startedAt: session.startedAt,
      currentStep: session.currentStep,
      completedSteps: Set.unmodifiable(ReviewStep.values),
      completed: true,
    );
  }

  Future<ReviewSchedule> getReviewSchedule() async {
    final account = await _accounts.findById(_ownerId);
    if (account == null) {
      throw StateError('There is no user account $_ownerId.');
    }
    return _toSchedule(account);
  }

  /// Reviews take place on [day] at [hour]:[minute] in the time zone of the
  /// device.
  ///
  /// Throws [WeeklyReviewValidationException] if there is no such time.
  Future<ReviewSchedule> setReviewSchedule(
    DayOfWeek day,
    int hour,
    int minute,
    bool enabled,
  ) async {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw const WeeklyReviewValidationException(
        'Choose a time between 00:00 and 23:59.',
      );
    }
    final schedule = _toSchedule(
      await _accounts.updateWeeklyReview(
        _ownerId,
        weeklyReviewDay: day.sqlName,
        weeklyReviewTime: '${_twoDigits(hour)}:${_twoDigits(minute)}',
        reviewReminderEnabled: enabled,
      ),
    );
    _notify();
    await _reminders.scheduleNext(schedule);
    return schedule;
  }

  /// Whether the Dashboard should remind the user of the review.
  Future<bool> isReviewReminderDue() async =>
      _reminders.isReminderDue(await getReviewSchedule(), _clock());

  /// For [ReviewStep.emptyInbox].
  Future<List<InboxItem>> getUnprocessedInboxItems() =>
      _gtd.getUnprocessedItems();

  /// The deferred tasks, and the other uncompleted tasks whose due date has
  /// passed. For [ReviewStep.reviewOverdueAndDeferred].
  Future<List<Task>> getOverdueAndDeferredTasks() async {
    final now = _clock().toUtc();
    return [
      for (final task in await _tasks.findTasks())
        if (task.status == TaskStatus.deferred ||
            (task.status != TaskStatus.completed &&
                (task.dueDate?.isBefore(now) ?? false)))
          task,
    ];
  }

  /// For [ReviewStep.reviewWeeklyReport].
  Future<ProgressReport> getWeeklyReport() =>
      _progress.generateReport(ReportPeriod.week);

  /// For [ReviewStep.reviewMissionStatement].
  Future<MissionStatement?> getCurrentMissionStatement() =>
      _missions.getCurrentMissionStatement();

  WeeklyReviewSession _requireSession() =>
      _session ?? (throw const NoActiveReviewSessionException());

  void _notify() {
    for (final listener in _listeners.toList()) {
      listener.onWeeklyReviewChanged();
    }
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static ReviewSchedule _toSchedule(UserAccountRecord account) {
    final [hour, minute, ...] = account.weeklyReviewTime.split(':');
    return ReviewSchedule(
      day: DayOfWeek.fromSqlName(account.weeklyReviewDay),
      hour: int.parse(hour),
      minute: int.parse(minute),
      reminderEnabled: account.reviewReminderEnabled,
      lastReviewAt: account.lastReviewAt,
    );
  }
}
