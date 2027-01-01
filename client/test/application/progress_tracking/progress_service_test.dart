import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

class _CountingListener implements ProgressChangedListener {
  var changes = 0;

  @override
  void onProgressChanged() => changes++;
}

void main() {
  /// In local time, like the clock of the device.
  final now = DateTime(2026, 12, 31, 23, 30);
  final today = DateTime.utc(2026, 12, 31);
  DateTime daysAgo(int days) => today.subtract(Duration(days: days));

  late LocalDatabase database;
  late ChangeLog changeLog;
  late TaskRepository taskRecords;
  late FocusAreaRepository focusAreas;
  late TimeSpentEntryRepository entries;
  late TaskManager tasks;
  late ProgressService service;
  late _CountingListener listener;

  /// Returns the outbox as `OPERATION table/record` and empties it.
  Future<List<String>> takeOutbox() async {
    final changes = await changeLog.pending();
    await changeLog.markSent([for (final change in changes) change.changeId]);
    return [
      for (final change in changes)
        '${change.operation.sqlName} ${change.tableName}/${change.recordId}',
    ];
  }

  setUp(() async {
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    taskRecords = TaskRepository(database, changeLog);
    focusAreas = FocusAreaRepository(database, changeLog);
    entries = TimeSpentEntryRepository(database, changeLog);
    final missions = MissionManager(
      ownerId: ownerId,
      missions: MissionRepository(database, changeLog),
      focusAreas: focusAreas,
      tasks: taskRecords,
    );
    tasks = TaskManager(
      ownerId: ownerId,
      missions: missions,
      tasks: taskRecords,
      subtasks: SubtaskRepository(database, changeLog),
      checklistItems: ChecklistItemRepository(database, changeLog),
    );
    var ids = 0;
    service = ProgressService(
      ownerId: ownerId,
      tasks: tasks,
      entries: entries,
      focusAreas: focusAreas,
      clock: () => now,
      idGenerator: () => 'id-${++ids}',
    );
    await insertUser(database);
    await insertOtherUser(database);
    await missions.saveMissionStatement('Live deliberately');
    await focusAreas.save(focusArea('health'));
    await focusAreas.save(focusArea('english', name: 'English'));
    await taskRecords.save(task('task'));
    await taskRecords.save(task('run', focusAreaId: 'health'));
    await taskRecords.save(
      task(
        'archived',
        focusAreaId: 'health',
        status: 'Completed',
        archived: true,
      ),
    );
    await taskRecords.save(task('foreign').copyWith(ownerId: otherOwnerId));
    await takeOutbox();
    listener = _CountingListener();
    service.subscribe(listener);
  });

  tearDown(() => database.close());

  const halfHour = Duration(minutes: 30);

  /// Stores an entry directly, as if its task had been editable.
  Future<void> store(
    String id,
    String taskId,
    DateTime date,
    int minutes, {
    String owner = ownerId,
  }) => entries.save(
    timeSpentEntry(id, taskId, date: date, minutes: minutes, owner: owner),
  );

  /// Checks that [request] fails with [error], writes nothing and tells nobody.
  Future<void> expectRejected(
    Future<Object?> Function() request,
    Matcher error,
  ) async {
    await takeOutbox();
    final changes = listener.changes;
    await expectLater(request(), throwsA(error));
    expect(await takeOutbox(), isEmpty);
    expect(listener.changes, changes);
  }

  final isInvalid = isA<ProgressValidationException>();
  final isEntryNotFound = isA<TimeSpentEntryNotFoundException>();
  final isTaskNotFound = isA<TaskNotFoundException>();
  final isStateError = isA<TaskStateException>();

  group('time entries', () {
    test('are logged for a calendar day', () async {
      final entry = await service.addTimeSpentEntry(
        'task',
        now,
        const Duration(minutes: 30, seconds: 59),
      );

      expect(entry.id, 'id-1');
      expect(entry.taskId, 'task');
      expect(entry.date, today);
      expect(entry.duration, halfHour);
      final stored = (await service.getTimeSpentEntries('task')).single;
      expect(stored.date, today);
      expect(stored.duration, halfHour);
      expect(await takeOutbox(), ['UPSERT time_spent_entry/id-1']);
      expect(listener.changes, 1);
    });

    test('are listed per task, latest first, and summed up', () async {
      await service.addTimeSpentEntry('task', daysAgo(2), halfHour);
      await service.addTimeSpentEntry('task', today, halfHour);
      await service.addTimeSpentEntry('run', today, halfHour);

      expect(
        [for (final e in await service.getTimeSpentEntries('task')) e.date],
        [today, daysAgo(2)],
      );
      expect(await service.getTotalTimeSpent('task'), const Duration(hours: 1));
      expect(await service.getTotalTimeSpent('unknown'), Duration.zero);
    });

    test('UC-6 3a: can be corrected and deleted', () async {
      await service.addTimeSpentEntry('task', today, halfHour);
      await takeOutbox();

      final edited = await service.editTimeSpentEntry(
        'id-1',
        const Duration(hours: 2, minutes: 15),
      );
      expect(edited.duration.inMinutes, 135);
      expect(edited.date, today);
      expect((await service.getTotalTimeSpent('task')).inMinutes, 135);

      await service.deleteTimeSpentEntry('id-1');
      expect(await service.getTimeSpentEntries('task'), isEmpty);
      expect(await takeOutbox(), [
        'UPSERT time_spent_entry/id-1',
        'DELETE time_spent_entry/id-1',
      ]);
      expect(listener.changes, 3);
      await expectRejected(
        () => service.deleteTimeSpentEntry('id-1'),
        isEntryNotFound,
      );
    });

    test('must last at least one minute', () async {
      await store('entry', 'task', today, 30);
      for (final duration in const [
        Duration.zero,
        Duration(seconds: 59),
        Duration(minutes: -5),
      ]) {
        await expectRejected(
          () => service.addTimeSpentEntry('task', today, duration),
          isInvalid,
        );
        await expectRejected(
          () => service.editTimeSpentEntry('entry', duration),
          isInvalid,
        );
      }
      expect(await service.getTotalTimeSpent('task'), halfHour);
    });

    test('of archived tasks cannot be changed', () async {
      await store('entry', 'archived', today, 30);
      for (final request in <Future<void> Function()>[
        () => service.addTimeSpentEntry('archived', today, halfHour),
        () => service.editTimeSpentEntry('entry', halfHour),
        () => service.deleteTimeSpentEntry('entry'),
      ]) {
        await expectRejected(request, isStateError);
      }
      expect(await service.getTotalTimeSpent('archived'), halfHour);
    });

    test('belong to one user', () async {
      await store('other', 'foreign', today, 30, owner: otherOwnerId);

      for (final id in ['foreign', 'unknown']) {
        await expectRejected(
          () => service.addTimeSpentEntry(id, today, halfHour),
          isTaskNotFound,
        );
      }
      for (final id in ['other', 'unknown']) {
        await expectRejected(
          () => service.editTimeSpentEntry(id, halfHour),
          isEntryNotFound,
        );
        await expectRejected(
          () => service.deleteTimeSpentEntry(id),
          isEntryNotFound,
        );
      }
      expect(await service.getTimeSpentEntries('foreign'), isEmpty);
      final mission = await service.getMissionProgress();
      expect(mission.totalTasks, 3);
      expect(mission.totalTimeSpent, Duration.zero);
    });
  });

  test('UC-6 1a: checklist completion is the share of done items', () async {
    expect(await service.getChecklistCompletion('task'), 0);

    final items = [
      for (final text in ['a', 'b', 'c', 'd'])
        await tasks.addChecklistItem('task', text),
    ];
    expect(await service.getChecklistCompletion('task'), 0);
    await tasks.toggleChecklistItem(items.first.id);
    expect(await service.getChecklistCompletion('task'), 0.25);
    for (final item in items.skip(1)) {
      await tasks.toggleChecklistItem(item.id);
    }
    expect(await service.getChecklistCompletion('task'), 1);
  });

  group('progress', () {
    test('of a Focus Area includes archived tasks (FR-7)', () async {
      await store('a', 'archived', daysAgo(400), 60);
      await store('b', 'run', today, 30);
      await store('c', 'task', today, 15);

      final summary = await service.getFocusAreaProgress('health');

      expect(summary.totalTasks, 2);
      expect(summary.completedTasks, 1);
      expect(summary.archivedTasks, 1);
      expect(summary.completionRate, 0.5);
      expect(summary.totalTimeSpent.inMinutes, 90);
    });

    test('of a Focus Area without tasks is zero', () async {
      final summary = await service.getFocusAreaProgress('english');

      expect(summary.totalTasks, 0);
      expect(summary.completedTasks, 0);
      expect(summary.completionRate, 0);
      expect(summary.totalTimeSpent, Duration.zero);
    });

    test('of the mission includes all tasks', () async {
      await store('a', 'archived', today, 60);
      await store('b', 'run', today, 30);
      await store('c', 'task', today, 15);

      final summary = await service.getMissionProgress();

      expect(summary.totalTasks, 3);
      expect(summary.completedTasks, 1);
      expect(summary.archivedTasks, 1);
      expect(summary.completionRate, closeTo(1 / 3, 1e-9));
      expect(summary.totalTimeSpent.inMinutes, 105);
    });
  });

  group('a report', () {
    for (final (period, days) in [
      (ReportPeriod.day, 1),
      (ReportPeriod.week, 7),
      (ReportPeriod.month, 30),
    ]) {
      test('for a ${period.name} covers $days days up to today', () async {
        final first = daysAgo(days - 1);
        await store('last', 'run', today, 1);
        await store('first', 'run', first, 10);
        await store('before', 'run', daysAgo(days), 100);
        await store('after', 'run', daysAgo(-1), 1000);

        final report = await service.generateReport(period);

        expect(report.period, period);
        expect(report.periodStart, first);
        expect(report.periodEnd, today);
        expect(report.totalTimeSpent.inMinutes, 11);
        expect(report.timePerFocusArea, {
          'health': const Duration(minutes: 11),
          // RAD scenario progressAndWeeklyReview: 0 hours on "English".
          'english': Duration.zero,
        });
        expect(report.directMissionTime, Duration.zero);
        expect(
          [for (final bucket in report.buckets) bucket.date],
          [for (var i = days - 1; i >= 0; i--) daysAgo(i)],
        );
        final bucketMinutes = [
          for (final bucket in report.buckets) bucket.timeSpent.inMinutes,
        ];
        expect(bucketMinutes.reduce((a, b) => a + b), 11);
        if (days > 1) {
          expect(bucketMinutes.first, 10);
          expect(bucketMinutes.last, 1);
        }
      });
    }

    test('can end on another day', () async {
      await store('a', 'run', daysAgo(10), 20);

      final report = await service.generateReport(
        ReportPeriod.day,
        referenceDate: DateTime(2026, 12, 21, 23, 59),
      );

      expect(report.periodEnd, daysAgo(10));
      expect(report.totalTimeSpent.inMinutes, 20);
    });

    test('keeps direct mission time apart', () async {
      await store('a', 'task', today, 20);
      await store('b', 'run', today, 30);

      final report = await service.generateReport(ReportPeriod.week);

      expect(report.directMissionTime.inMinutes, 20);
      expect(report.timePerFocusArea['health'], halfHour);
      expect(report.totalTimeSpent.inMinutes, 50);
    });

    test('counts each completed task worked on, also archived ones', () async {
      await taskRecords.save(task('done', status: 'Completed'));
      await taskRecords.save(task('old', status: 'Completed'));
      await store('a', 'archived', today, 10);
      await store('b', 'archived', daysAgo(1), 10);
      await store('c', 'done', today, 10);
      await store('d', 'run', today, 10);
      await store('e', 'old', daysAgo(7), 10);

      final report = await service.generateReport(ReportPeriod.week);

      expect(report.completedTasks, 2);
    });

    test('contains removed Focus Areas only if time was spent', () async {
      await focusAreas.save(focusArea('unused'));
      await focusAreas.delete('unused');
      await store('a', 'archived', today, 10);
      await store('b', 'run', daysAgo(20), 10);
      await focusAreas.delete('health');

      final day = await service.generateReport(ReportPeriod.day);
      expect(day.timePerFocusArea, {
        'english': Duration.zero,
        'health': const Duration(minutes: 10),
      });
      final earlier = await service.generateReport(
        ReportPeriod.day,
        referenceDate: daysAgo(5),
      );
      expect(earlier.timePerFocusArea, {'english': Duration.zero});
    });
  });

  test('observes TaskManager until it is disposed of', () async {
    await tasks.changeStatus('run', TaskStatus.inProgress);
    expect(listener.changes, 1);
    await tasks.changeStatus('run', TaskStatus.completed);
    expect(listener.changes, 2);
    expect((await service.getFocusAreaProgress('health')).completionRate, 1);
    await service.addTimeSpentEntry('task', today, halfHour);
    await tasks.deleteTask('task');
    expect(listener.changes, 4);
    expect((await service.getMissionProgress()).totalTimeSpent, Duration.zero);

    service.dispose();
    await tasks.changeStatus('run', TaskStatus.inProgress);
    expect(listener.changes, 4);
  });

  test('ProgressCalculator sums up days inclusively', () {
    const calculator = ProgressCalculator();
    final list = [
      for (final days in [0, 1, 2])
        TimeSpentEntry(
          id: '$days',
          taskId: 'task',
          date: daysAgo(days),
          duration: halfHour,
        ),
    ];

    expect(calculator.timeSpent(list).inMinutes, 90);
    expect(calculator.timeSpent(list, from: daysAgo(1)).inMinutes, 60);
    expect(
      calculator
          .timeSpent(list, from: DateTime(2026, 12, 30, 18), to: daysAgo(1))
          .inMinutes,
      30,
    );
    expect(calculator.timeSpent([]), Duration.zero);
    expect(calculator.completionRate([]), 0);
  });
}
