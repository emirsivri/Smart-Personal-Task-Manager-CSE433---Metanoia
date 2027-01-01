import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sptm_client/infrastructure/platform_services/platform_services.dart';

import '../../support/records.dart';

class _RecordingNotifications implements NotificationScheduler {
  final calls = <String>[];

  @override
  Future<void> schedule(String id, DateTime at, String message) async =>
      calls.add('schedule $id $at');

  @override
  Future<void> cancel(String id) async => calls.add('cancel $id');
}

class _CountingListener implements WeeklyReviewChangedListener {
  var changes = 0;

  @override
  void onWeeklyReviewChanged() => changes++;
}

ReviewSchedule _schedule({
  DayOfWeek day = DayOfWeek.sunday,
  int hour = 19,
  int minute = 0,
  bool enabled = true,
  DateTime? lastReviewAt,
}) => ReviewSchedule(
  day: day,
  hour: hour,
  minute: minute,
  reminderEnabled: enabled,
  lastReviewAt: lastReviewAt,
);

void main() {
  // All in local time. 27 December 2026 is a Sunday.
  final sunday = DateTime(2026, 12, 27, 19);
  final nextSunday = DateTime(2027, 1, 3, 19);
  final previousSunday = DateTime(2026, 12, 20, 19);

  late _RecordingNotifications notifications;
  setUp(() => notifications = _RecordingNotifications());

  test('DayOfWeek matches DateTime.weekday and the stored names', () {
    expect(DayOfWeek.values, hasLength(DateTime.daysPerWeek));
    expect(DayOfWeek.monday.weekday, DateTime.monday);
    expect(DayOfWeek.sunday.weekday, DateTime.sunday);
    for (final day in DayOfWeek.values) {
      expect(DayOfWeek.fromSqlName(day.sqlName), day);
    }
  });

  group('ReviewReminderScheduler', () {
    late ReviewReminderScheduler scheduler;
    setUp(
      () => scheduler = ReviewReminderScheduler(
        notifications,
        clock: () => DateTime(2026, 12, 31, 12),
      ),
    );

    test('finds the slots around a moment', () {
      for (final (now, recent, next) in [
        (DateTime(2026, 12, 31, 12), sunday, nextSunday),
        (sunday.subtract(const Duration(minutes: 1)), previousSunday, sunday),
        (sunday, sunday, nextSunday),
        (sunday.add(const Duration(hours: 2)), sunday, nextSunday),
        (DateTime(2026, 12, 28), sunday, nextSunday),
      ]) {
        expect(scheduler.mostRecentSlot(_schedule(), now), recent);
        expect(scheduler.nextSlot(_schedule(), now), next);
        // The time zone of the argument does not matter.
        expect(scheduler.mostRecentSlot(_schedule(), now.toUtc()), recent);
        expect(scheduler.nextSlot(_schedule(), now.toUtc()), next);
      }
    });

    test('finds slots on every day of the week', () {
      final now = DateTime(2026, 12, 31, 12);
      for (final day in DayOfWeek.values) {
        final schedule = _schedule(day: day, hour: 8, minute: 5);
        final recent = scheduler.mostRecentSlot(schedule, now);
        final next = scheduler.nextSlot(schedule, now);
        for (final slot in [recent, next]) {
          expect(slot.weekday, day.weekday);
          expect((slot.hour, slot.minute), (8, 5));
        }
        expect(recent.isAfter(now), isFalse);
        expect(next.isAfter(now), isTrue);
        expect(DateTime(recent.year, recent.month, recent.day + 7, 8, 5), next);
      }
    });

    test('is due until a review was finished since the last slot', () {
      bool isDue(DateTime? lastReviewAt, DateTime now, {bool enabled = true}) =>
          scheduler.isReminderDue(
            _schedule(lastReviewAt: lastReviewAt?.toUtc(), enabled: enabled),
            now,
          );
      final before = sunday.subtract(const Duration(minutes: 1));
      final after = sunday.add(const Duration(minutes: 1));

      expect(isDue(null, before), isTrue);
      expect(isDue(null, before, enabled: false), isFalse);
      expect(isDue(previousSunday, before), isFalse);
      expect(isDue(previousSunday, sunday), isTrue);
      expect(isDue(previousSunday, after), isTrue);
      expect(isDue(previousSunday, after, enabled: false), isFalse);
      expect(isDue(before, after), isTrue);
      expect(isDue(sunday, after), isFalse);
      expect(isDue(after, nextSunday), isTrue);
    });

    test('schedules or cancels the notification', () async {
      await scheduler.scheduleNext(_schedule());
      await scheduler.scheduleNext(_schedule(enabled: false));
      await scheduler.cancel();
      expect(notifications.calls, [
        'schedule weekly-review $nextSunday',
        'cancel weekly-review',
        'cancel weekly-review',
      ]);
    });
  });

  group('WeeklyReviewService', () {
    late DateTime now;
    late LocalDatabase database;
    late ChangeLog changeLog;
    late TaskRepository taskRecords;
    late MissionManager missions;
    late GTDService gtd;
    late ProgressService progress;
    late WeeklyReviewService service;
    late _CountingListener listener;

    Future<List<ChangeLogEntry>> takeOutbox() async {
      final changes = await changeLog.pending();
      await changeLog.markSent([for (final change in changes) change.changeId]);
      return changes;
    }

    setUp(() async {
      now = DateTime(2026, 12, 31, 12);
      DateTime clock() => now;
      database = LocalDatabase.inMemory();
      changeLog = ChangeLog(database);
      taskRecords = TaskRepository(database, changeLog);
      final focusAreas = FocusAreaRepository(database, changeLog);
      missions = MissionManager(
        ownerId: ownerId,
        missions: MissionRepository(database, changeLog),
        focusAreas: focusAreas,
        tasks: taskRecords,
      );
      final tasks = TaskManager(
        ownerId: ownerId,
        missions: missions,
        tasks: taskRecords,
        subtasks: SubtaskRepository(database, changeLog),
        checklistItems: ChecklistItemRepository(database, changeLog),
      );
      gtd = GTDService(
        ownerId: ownerId,
        tasks: tasks,
        inboxItems: InboxItemRepository(database, changeLog),
        contexts: ContextRepository(database, changeLog),
        taskContexts: TaskContextRepository(database, changeLog),
      );
      progress = ProgressService(
        ownerId: ownerId,
        tasks: tasks,
        entries: TimeSpentEntryRepository(database, changeLog),
        focusAreas: focusAreas,
        clock: clock,
      );
      service = WeeklyReviewService(
        ownerId: ownerId,
        gtd: gtd,
        tasks: tasks,
        progress: progress,
        missions: missions,
        accounts: UserAccountRepository(database, changeLog, clock: clock),
        reminders: ReviewReminderScheduler(notifications, clock: clock),
        clock: clock,
      );
      await insertUser(database);
      await insertOtherUser(database);
      await missions.saveMissionStatement('Live deliberately');
      await takeOutbox();
      listener = _CountingListener();
      service.subscribe(listener);
    });

    tearDown(() => database.close());

    /// Checks that [request] fails with [T] and has no effect.
    Future<void> expectRejected<T>(Future<Object?> Function() request) async {
      final session = service.activeSession;
      final changes = listener.changes;
      await expectLater(request(), throwsA(isA<T>()));
      expect(service.activeSession, same(session));
      expect(listener.changes, changes);
      expect(notifications.calls, isEmpty);
      expect(await takeOutbox(), isEmpty);
    }

    test('UC-7: a finished review settles the reminder', () async {
      expect(await service.isReviewReminderDue(), isTrue);

      final session = await service.startReview();
      expect(session.startedAt, now.toUtc());
      expect(session.startedAt.isUtc, isTrue);
      expect(session.currentStep, ReviewStep.emptyInbox);
      expect(session.completedSteps, isEmpty);
      expect(session.completed, isFalse);
      expect(await service.startReview(), same(session));

      for (final (step, next) in [
        (ReviewStep.emptyInbox, ReviewStep.reviewOverdueAndDeferred),
        (ReviewStep.reviewOverdueAndDeferred, ReviewStep.reviewWeeklyReport),
        (ReviewStep.reviewWeeklyReport, ReviewStep.reviewMissionStatement),
        (ReviewStep.reviewMissionStatement, ReviewStep.reviewMissionStatement),
      ]) {
        final updated = await service.completeStep(step);
        expect(updated.currentStep, next);
        expect(updated.completedSteps, contains(step));
        expect(service.activeSession, same(updated));
      }
      expect(listener.changes, 5);
      expect(await service.isReviewReminderDue(), isTrue);

      now = now.add(const Duration(minutes: 20));
      final finished = await service.finishReview();
      expect(finished.completed, isTrue);
      expect(finished.startedAt, session.startedAt);
      expect(finished.completedSteps, ReviewStep.values.toSet());
      expect(service.activeSession, isNull);
      expect((await service.getReviewSchedule()).lastReviewAt, now.toUtc());
      expect(await service.isReviewReminderDue(), isFalse);
      expect(notifications.calls, ['schedule weekly-review $nextSunday']);
      expect(listener.changes, 6);

      now = nextSunday;
      expect(await service.isReviewReminderDue(), isTrue);
    });

    test('steps cannot be skipped, but completed again', () async {
      await expectRejected<NoActiveReviewSessionException>(
        () => service.completeStep(ReviewStep.emptyInbox),
      );
      await expectRejected<NoActiveReviewSessionException>(
        service.finishReview,
      );

      await service.startReview();
      await expectRejected<WeeklyReviewValidationException>(
        () => service.completeStep(ReviewStep.reviewWeeklyReport),
      );
      await expectRejected<WeeklyReviewValidationException>(
        service.finishReview,
      );
      final session = await service.completeStep(ReviewStep.emptyInbox);
      expect(await service.completeStep(ReviewStep.emptyInbox), same(session));
    });

    test('UC-7 1a: postponing keeps the reminder', () async {
      await service.startReview();
      await service.completeStep(ReviewStep.emptyInbox);

      await service.postponeReview();

      expect(service.activeSession, isNull);
      expect(listener.changes, 3);
      expect(await service.isReviewReminderDue(), isTrue);
      expect((await service.getReviewSchedule()).lastReviewAt, isNull);
      expect(await takeOutbox(), isEmpty);
      expect((await service.startReview()).currentStep, ReviewStep.emptyInbox);
    });

    test('UC-7 6a: an unchanged Mission Statement keeps its version', () async {
      await service.startReview();
      for (final step in ReviewStep.values) {
        await service.completeStep(step);
      }
      await service.finishReview();

      final statement = await service.getCurrentMissionStatement();
      expect(statement!.currentVersion, 1);
      expect(await missions.getVersionHistory(), hasLength(1));
    });

    test('the steps show what is to be reviewed', () async {
      await gtd.captureInboxItem('Call Sam');
      final done = await gtd.captureInboxItem('Done');
      await gtd.deleteInboxItem(done.id);
      await FocusAreaRepository(database, changeLog).save(focusArea('area'));
      await taskRecords.save(task('run', focusAreaId: 'area'));
      await progress.addTimeSpentEntry('run', now, const Duration(hours: 1));

      expect(
        (await service.getUnprocessedInboxItems()).single.text,
        'Call Sam',
      );
      final report = await service.getWeeklyReport();
      expect(report.period, ReportPeriod.week);
      expect(report.timePerFocusArea, {'area': const Duration(hours: 1)});
      expect(
        (await service.getCurrentMissionStatement())!.currentText,
        'Live deliberately',
      );
    });

    test('collects overdue and deferred tasks', () async {
      final past = now.toUtc().subtract(const Duration(minutes: 1));
      final future = now.toUtc().add(const Duration(minutes: 1));
      for (final (id, status, dueDate) in [
        ('overdue', 'NotStarted', past),
        ('started', 'InProgress', past),
        ('deferred', 'Deferred', null),
        ('deferred-later', 'Deferred', future),
        ('now', 'NotStarted', now.toUtc()),
        ('later', 'NotStarted', future),
        ('undated', 'InProgress', null),
        ('completed', 'Completed', past),
      ]) {
        await taskRecords.save(
          task(id, status: status).copyWith(dueDate: Value(dueDate)),
        );
      }
      await taskRecords.save(
        task(
          'archived',
          status: 'Completed',
          archived: true,
        ).copyWith(dueDate: Value(past)),
      );
      await taskRecords.save(
        task('foreign', status: 'Deferred').copyWith(ownerId: otherOwnerId),
      );

      expect(
        {for (final t in await service.getOverdueAndDeferredTasks()) t.id},
        {'overdue', 'started', 'deferred', 'deferred-later'},
      );
    });

    test('the schedule is stored and logged for a real account', () async {
      final initial = await service.getReviewSchedule();
      expect(initial.day, DayOfWeek.sunday);
      expect((initial.hour, initial.minute), (19, 0));
      expect(initial.reminderEnabled, isTrue);

      await service.setReviewSchedule(DayOfWeek.friday, 8, 5, true);

      final schedule = await service.getReviewSchedule();
      expect(schedule.day, DayOfWeek.friday);
      expect((schedule.hour, schedule.minute), (8, 5));
      expect(notifications.calls, [
        'schedule weekly-review ${DateTime(2027, 1, 1, 8, 5)}',
      ]);
      expect(listener.changes, 1);
      final change = (await takeOutbox()).single;
      expect((change.tableName, change.recordId), ('user_account', ownerId));
      expect(change.operation, ChangeOperation.upsert);
      expect(change.payload, containsPair('weekly_review_day', 'Friday'));
      expect(change.payload, containsPair('weekly_review_time', '08:05'));

      await service.setReviewSchedule(DayOfWeek.friday, 8, 5, false);
      expect(notifications.calls.last, 'cancel weekly-review');
      expect(await service.isReviewReminderDue(), isFalse);
      final other = await UserAccountRepository(
        database,
        changeLog,
      ).findById(otherOwnerId);
      expect(other!.weeklyReviewDay, 'Sunday');
    });

    test('invalid times are rejected', () async {
      for (final (hour, minute) in [(-1, 0), (24, 0), (8, -1), (8, 60)]) {
        await expectRejected<WeeklyReviewValidationException>(
          () => service.setReviewSchedule(DayOfWeek.monday, hour, minute, true),
        );
      }
      expect((await service.getReviewSchedule()).day, DayOfWeek.sunday);
      await service.setReviewSchedule(DayOfWeek.monday, 0, 0, true);
      await service.setReviewSchedule(DayOfWeek.monday, 23, 59, true);
    });
  });
}
