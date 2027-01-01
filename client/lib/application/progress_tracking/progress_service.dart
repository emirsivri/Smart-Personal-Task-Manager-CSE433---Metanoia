import 'package:sptm_client/application/progress_tracking/progress_calculator.dart';
import 'package:sptm_client/application/progress_tracking/progress_changed_listener.dart';
import 'package:sptm_client/application/progress_tracking/progress_exceptions.dart';
import 'package:sptm_client/application/progress_tracking/progress_report.dart';
import 'package:sptm_client/application/progress_tracking/progress_summary.dart';
import 'package:sptm_client/application/progress_tracking/report_generator.dart';
import 'package:sptm_client/application/progress_tracking/report_period.dart';
import 'package:sptm_client/application/progress_tracking/time_spent_entry.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:uuid/uuid.dart';

/// Facade of `ProgressTracking`: the TimeSpentEntries, progress figures and
/// reports of one user (FR-6, FR-7, UC-6).
///
/// Records of other users are treated as if they did not exist. Logging time
/// for an unknown task causes a [TaskNotFoundException], and changing the time
/// of an archived one a [TaskStateException].
///
/// Observes `TaskManager` until [dispose] is called, because changes to tasks
/// affect the figures too.
class ProgressService implements TaskChangedListener {
  ProgressService({
    required this._ownerId,
    required this._tasks,
    required this._entries,
    required this._focusAreas,
    this._calculator = const ProgressCalculator(),
    this._reportGenerator = const ReportGenerator(),
    this._clock = DateTime.now,
    this._idGenerator = _uuid,
  }) {
    _tasks.subscribe(this);
  }

  final String _ownerId;
  final TaskManager _tasks;
  final TimeSpentEntryRepository _entries;
  final FocusAreaRepository _focusAreas;
  final ProgressCalculator _calculator;
  final ReportGenerator _reportGenerator;

  /// In the time zone of the user, since it decides which day is today.
  final DateTime Function() _clock;
  final String Function() _idGenerator;
  final _listeners = <ProgressChangedListener>{};

  static String _uuid() => const Uuid().v4();

  void subscribe(ProgressChangedListener listener) => _listeners.add(listener);

  void unsubscribe(ProgressChangedListener listener) =>
      _listeners.remove(listener);

  void dispose() => _tasks.unsubscribe(this);

  @override
  void onTaskChanged(Task task) => _notify();

  /// Logs time for the calendar day of [date]. Seconds are dropped.
  ///
  /// Throws [ProgressValidationException] if [duration] is under one minute.
  Future<TimeSpentEntry> addTimeSpentEntry(
    String taskId,
    DateTime date,
    Duration duration,
  ) async {
    final minutes = _requireMinutes(duration);
    await _requireEditableTask(taskId);
    final record = TimeSpentEntryRecord(
      id: _idGenerator(),
      ownerId: _ownerId,
      taskId: taskId,
      date: ProgressCalculator.dayOf(date),
      durationMinutes: minutes,
      updatedAt: _clock(),
      version: 0,
      deleted: false,
    );
    await _entries.save(record);
    _notify();
    return _toEntry(record);
  }

  /// Corrects a duration (UC-6 3a).
  ///
  /// Throws [ProgressValidationException] if [duration] is under one minute.
  Future<TimeSpentEntry> editTimeSpentEntry(
    String id,
    Duration duration,
  ) async {
    final minutes = _requireMinutes(duration);
    final record = await _requireEditableEntry(id);
    final updated = record.copyWith(durationMinutes: minutes);
    await _entries.save(updated);
    _notify();
    return _toEntry(updated);
  }

  /// Removes an entry that was logged by mistake (UC-6 3a).
  Future<void> deleteTimeSpentEntry(String id) async {
    await _requireEditableEntry(id);
    await _entries.delete(id);
    _notify();
  }

  /// Returns the entries of the task, latest day first.
  Future<List<TimeSpentEntry>> getTimeSpentEntries(String taskId) =>
      _findEntries(taskId: taskId);

  Future<Duration> getTotalTimeSpent(String taskId) async =>
      _calculator.timeSpent(await getTimeSpentEntries(taskId));

  /// The share of completed ChecklistItems, from 0 to 1, and 0 if there are
  /// none (UC-6 1a).
  Future<double> getChecklistCompletion(String taskId) async {
    final items = await _tasks.getChecklistItems(taskId);
    return items.isEmpty
        ? 0
        : items.where((item) => item.done).length / items.length;
  }

  /// Includes the archived tasks of the Focus Area (FR-7).
  Future<ProgressSummary> getFocusAreaProgress(String focusAreaId) async {
    final tasks = await _tasks.findTasks(
      TaskFilter(focusAreaId: focusAreaId, includeArchived: true),
    );
    final taskIds = {for (final task in tasks) task.id};
    final entries = await _findEntries();
    return _summarize(
      tasks,
      entries.where((entry) => taskIds.contains(entry.taskId)),
    );
  }

  /// Covers all tasks, because each of them serves the mission, either directly
  /// or through a Focus Area. Includes the archived ones (FR-7).
  Future<ProgressSummary> getMissionProgress() async => _summarize(
    await _tasks.findTasks(const TaskFilter(includeArchived: true)),
    await _findEntries(),
  );

  /// Reports on the [period] that ends on the day of [referenceDate], which is
  /// today by default.
  Future<ProgressReport> generateReport(
    ReportPeriod period, {
    DateTime? referenceDate,
  }) async {
    final lastDay = referenceDate ?? _clock();
    final window = _reportGenerator.windowOf(period, lastDay);
    final focusAreas = await _focusAreas.findAll();
    return _reportGenerator.build(
      period,
      referenceDate: lastDay,
      tasks: await _tasks.findTasks(const TaskFilter(includeArchived: true)),
      entries: await _findEntries(from: window.start, to: window.end),
      focusAreaIds: [
        for (final area in focusAreas)
          if (area.ownerId == _ownerId) area.id,
      ],
    );
  }

  Future<List<TimeSpentEntry>> _findEntries({
    String? taskId,
    DateTime? from,
    DateTime? to,
  }) async => [
    for (final record in await _entries.findAll(
      filter: TimeSpentEntryRecordFilter(
        ownerId: _ownerId,
        taskId: taskId,
        fromDate: from,
        toDate: to,
      ),
    ))
      _toEntry(record),
  ];

  ProgressSummary _summarize(
    List<Task> tasks,
    Iterable<TimeSpentEntry> entries,
  ) => ProgressSummary(
    totalTasks: tasks.length,
    completedTasks: tasks
        .where((task) => task.status == TaskStatus.completed)
        .length,
    archivedTasks: tasks.where((task) => task.archived).length,
    completionRate: _calculator.completionRate(tasks),
    totalTimeSpent: _calculator.timeSpent(entries),
  );

  Future<TimeSpentEntryRecord> _requireEditableEntry(String id) async {
    final record = await _entries.findById(id);
    if (record == null || record.ownerId != _ownerId) {
      throw TimeSpentEntryNotFoundException(id);
    }
    await _requireEditableTask(record.taskId);
    return record;
  }

  Future<void> _requireEditableTask(String id) async {
    final task = await _tasks.getTaskById(id);
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    if (task.archived) {
      throw const TaskStateException(
        'The time spent on archived tasks cannot be changed.',
      );
    }
  }

  static int _requireMinutes(Duration duration) {
    if (duration.inMinutes <= 0) {
      throw const ProgressValidationException('Enter at least one minute.');
    }
    return duration.inMinutes;
  }

  void _notify() {
    for (final listener in _listeners.toList()) {
      listener.onProgressChanged();
    }
  }

  static TimeSpentEntry _toEntry(TimeSpentEntryRecord record) => TimeSpentEntry(
    id: record.id,
    taskId: record.taskId,
    date: record.date,
    duration: Duration(minutes: record.durationMinutes),
  );
}
