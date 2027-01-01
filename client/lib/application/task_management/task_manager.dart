import 'dart:async';

import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/checklist_item.dart';
import 'package:sptm_client/application/task_management/covey_quadrant.dart';
import 'package:sptm_client/application/task_management/priority.dart';
import 'package:sptm_client/application/task_management/subtask.dart';
import 'package:sptm_client/application/task_management/task.dart';
import 'package:sptm_client/application/task_management/task_changed_listener.dart';
import 'package:sptm_client/application/task_management/task_data.dart';
import 'package:sptm_client/application/task_management/task_exceptions.dart';
import 'package:sptm_client/application/task_management/task_filter.dart';
import 'package:sptm_client/application/task_management/task_status.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:uuid/uuid.dart';

/// Facade of `TaskManagement`: the Tasks of one user with their Subtasks and
/// ChecklistItems (FR-2, UC-2).
///
/// Records of other users are treated as if they did not exist. Archived tasks
/// can only be read and deleted; any other change to them throws a
/// [TaskStateException].
class TaskManager {
  TaskManager({
    required this._ownerId,
    required this._missions,
    required this._tasks,
    required this._subtasks,
    required this._checklistItems,
    this._clock = _utcNow,
    this._idGenerator = _uuid,
  });

  /// The transitions of RAD Figure 3.
  static const _transitions = {
    TaskStatus.notStarted: {TaskStatus.inProgress, TaskStatus.deferred},
    TaskStatus.inProgress: {
      TaskStatus.notStarted,
      TaskStatus.completed,
      TaskStatus.deferred,
    },
    TaskStatus.deferred: {TaskStatus.inProgress},
    TaskStatus.completed: {TaskStatus.inProgress},
  };

  final String _ownerId;
  final MissionManager _missions;
  final TaskRepository _tasks;
  final SubtaskRepository _subtasks;
  final ChecklistItemRepository _checklistItems;
  final DateTime Function() _clock;
  final String Function() _idGenerator;
  final _listeners = <TaskChangedListener>{};

  static DateTime _utcNow() => DateTime.now().toUtc();

  static String _uuid() => const Uuid().v4();

  void subscribe(TaskChangedListener listener) => _listeners.add(listener);

  void unsubscribe(TaskChangedListener listener) => _listeners.remove(listener);

  /// Throws [TaskValidationException] if [data] is invalid.
  Future<Task> createTask(TaskData data) async {
    await _validate(data);
    return _save(
      _taskRecord(
        data,
        id: _idGenerator(),
        status: TaskStatus.notStarted.sqlName,
        quadrant: null,
        nextAction: false,
        version: 0,
      ),
    );
  }

  /// Replaces the properties in [data] and keeps all others.
  ///
  /// Throws [TaskValidationException] if [data] is invalid.
  Future<Task> updateTask(String id, TaskData data) async {
    final record = await _requireEditableTask(id);
    await _validate(data);
    return _save(
      _taskRecord(
        data,
        id: record.id,
        status: record.status,
        quadrant: record.quadrant,
        nextAction: record.nextAction,
        version: record.version,
      ),
    );
  }

  /// Deletes the task together with its Subtasks and ChecklistItems.
  Future<void> deleteTask(String id) async {
    final record = await _requireTask(id);
    await _tasks.delete(id);
    await _notify(_toTask(record));
  }

  /// Whether [archiveTask] accepts [task] in its current state.
  bool canArchive(Task task) =>
      !task.archived && task.status == TaskStatus.completed;

  /// Archives a completed task. This cannot be undone.
  Future<Task> archiveTask(String id) async {
    final record = await _requireEditableTask(id);
    if (!canArchive(_toTask(record))) {
      throw const TaskStateException('Only completed tasks can be archived.');
    }
    return _save(record.copyWith(archived: true));
  }

  /// The statuses that [task] can change to according to RAD Figure 3.
  Set<TaskStatus> allowedNextStatuses(Task task) =>
      task.archived ? const {} : _transitions[task.status]!;

  /// Throws [TaskStateException] if RAD Figure 3 has no such transition, or if
  /// the task would be reopened although its Focus Area has been removed.
  Future<Task> changeStatus(String id, TaskStatus status) async {
    final record = await _requireEditableTask(id);
    final current = TaskStatus.fromSqlName(record.status);
    if (status == current) {
      return _toTask(record);
    }
    if (!allowedNextStatuses(_toTask(record)).contains(status)) {
      throw TaskStateException(
        'A task cannot change from ${current.sqlName} to ${status.sqlName}.',
      );
    }
    if (current == TaskStatus.completed) {
      final focusAreaId = record.focusAreaId;
      if (focusAreaId != null &&
          await _missions.getFocusAreaById(focusAreaId) == null) {
        throw const TaskStateException(
          'The Focus Area of this task has been removed. Link the task to the '
          'Mission Statement or another Focus Area before reopening it.',
        );
      }
    }
    return _save(record.copyWith(status: status.sqlName));
  }

  /// Returns null if there is no such task.
  Future<Task?> getTaskById(String id) async {
    final record = await _findTask(id);
    return record == null ? null : _toTask(record);
  }

  /// Leaves out archived tasks unless [filter] includes them.
  Future<List<Task>> findTasks([TaskFilter? filter]) async {
    final criteria = filter ?? const TaskFilter();
    final records = await _tasks.findAll(
      filter: TaskRecordFilter(
        focusAreaId: criteria.focusAreaId,
        contextId: criteria.contextId,
        dueBefore: criteria.dueBefore,
        status: criteria.status?.sqlName,
        includeArchived: criteria.includeArchived,
      ),
    );
    return [
      for (final record in records)
        if (record.ownerId == _ownerId) _toTask(record),
    ];
  }

  /// Stores the quadrant that the user chose, or null to unclassify the task.
  ///
  /// For `Prioritization`.
  Future<Task> setQuadrant(String id, CoveyQuadrant? quadrant) async {
    final record = await _requireEditableTask(id);
    return _save(
      _taskRecord(
        _toTaskData(record),
        id: record.id,
        status: record.status,
        quadrant: quadrant?.sqlName,
        nextAction: record.nextAction,
        version: record.version,
      ),
    );
  }

  /// For `GTDWorkflow`.
  Future<Task> setNextAction(String id, bool nextAction) async {
    final record = await _requireEditableTask(id);
    return _save(record.copyWith(nextAction: nextAction));
  }

  /// Appends a Subtask to the task.
  ///
  /// Throws [TaskValidationException] if [title] is blank.
  Future<Subtask> addSubtask(String taskId, String title) async {
    final validTitle = _requireText(title, 'title');
    await _requireEditableTask(taskId);
    final existing = await _subtasks.findAll(filter: taskId);
    final record = SubtaskRecord(
      id: _idGenerator(),
      ownerId: _ownerId,
      taskId: taskId,
      title: validTitle,
      status: TaskStatus.notStarted.sqlName,
      position: existing.isEmpty ? 0 : existing.last.position + 1,
      updatedAt: _clock(),
      version: 0,
      deleted: false,
    );
    await _subtasks.save(record);
    return _toSubtask(record);
  }

  /// Unlike a Task, a Subtask can change from any status to any other.
  Future<Subtask> updateSubtaskStatus(
    String subtaskId,
    TaskStatus status,
  ) async {
    final record = await _subtasks.findById(subtaskId);
    if (record == null || record.ownerId != _ownerId) {
      throw SubtaskNotFoundException(subtaskId);
    }
    await _requireEditableTask(record.taskId);
    final updated = record.copyWith(status: status.sqlName);
    await _subtasks.save(updated);
    return _toSubtask(updated);
  }

  /// Returns the Subtasks in display order.
  Future<List<Subtask>> getSubtasks(String taskId) async => [
    for (final record in await _subtasks.findAll(filter: taskId))
      if (record.ownerId == _ownerId) _toSubtask(record),
  ];

  /// Appends a ChecklistItem to the task.
  ///
  /// Throws [TaskValidationException] if [text] is blank.
  Future<ChecklistItem> addChecklistItem(String taskId, String text) async {
    final validText = _requireText(text, 'text');
    await _requireEditableTask(taskId);
    final existing = await _checklistItems.findAll(filter: taskId);
    final record = ChecklistItemRecord(
      id: _idGenerator(),
      ownerId: _ownerId,
      taskId: taskId,
      content: validText,
      done: false,
      position: existing.isEmpty ? 0 : existing.last.position + 1,
      updatedAt: _clock(),
      version: 0,
      deleted: false,
    );
    await _checklistItems.save(record);
    return _toChecklistItem(record);
  }

  Future<ChecklistItem> toggleChecklistItem(String itemId) async {
    final record = await _checklistItems.findById(itemId);
    if (record == null || record.ownerId != _ownerId) {
      throw ChecklistItemNotFoundException(itemId);
    }
    await _requireEditableTask(record.taskId);
    final updated = record.copyWith(done: !record.done);
    await _checklistItems.save(updated);
    return _toChecklistItem(updated);
  }

  /// Returns the ChecklistItems in display order.
  Future<List<ChecklistItem>> getChecklistItems(String taskId) async => [
    for (final record in await _checklistItems.findAll(filter: taskId))
      if (record.ownerId == _ownerId) _toChecklistItem(record),
  ];

  Future<TaskRecord?> _findTask(String id) async {
    final record = await _tasks.findById(id);
    return record?.ownerId == _ownerId ? record : null;
  }

  Future<TaskRecord> _requireTask(String id) async =>
      await _findTask(id) ?? (throw TaskNotFoundException(id));

  Future<TaskRecord> _requireEditableTask(String id) async {
    final record = await _requireTask(id);
    if (record.archived) {
      throw const TaskStateException('Archived tasks cannot be changed.');
    }
    return record;
  }

  /// Reports all invalid fields of [data] at once.
  Future<void> _validate(TaskData data) async {
    final invalidFields = {
      if (data.title.trim().isEmpty) 'title',
      ...await _invalidLinks(data.missionStatementId, data.focusAreaId),
    };
    if (invalidFields.isNotEmpty) {
      throw TaskValidationException(invalidFields);
    }
  }

  /// A task needs exactly one link, and its target must exist.
  Future<Set<String>> _invalidLinks(
    String? missionStatementId,
    String? focusAreaId,
  ) async {
    if ((missionStatementId == null) == (focusAreaId == null)) {
      return {'missionStatementId', 'focusAreaId'};
    }
    if (focusAreaId != null) {
      final focusArea = await _missions.getFocusAreaById(focusAreaId);
      return {if (focusArea == null) 'focusAreaId'};
    }
    final statement = await _missions.getCurrentMissionStatement();
    return {if (statement?.id != missionStatementId) 'missionStatementId'};
  }

  /// Returns [value] without surrounding whitespace.
  static String _requireText(String value, String field) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw TaskValidationException({field});
    }
    return trimmed;
  }

  Future<Task> _save(TaskRecord record) async {
    await _tasks.save(record);
    final task = _toTask(record);
    await _notify(task);
    return task;
  }

  /// The change is already stored, so a failing listener must not make it look
  /// failed to the caller. Its error is reported as uncaught instead.
  Future<void> _notify(Task task) async {
    for (final listener in _listeners.toList()) {
      try {
        await listener.onTaskChanged(task);
      } catch (error, stackTrace) {
        Zone.current.handleUncaughtError(error, stackTrace);
      }
    }
  }

  /// A record of a task that is not archived.
  TaskRecord _taskRecord(
    TaskData data, {
    required String id,
    required String status,
    required String? quadrant,
    required bool nextAction,
    required int version,
  }) => TaskRecord(
    id: id,
    ownerId: _ownerId,
    title: data.title.trim(),
    description: data.description.trim(),
    dueDate: data.dueDate?.toUtc(),
    location: data.location,
    priority: data.priority.sqlName,
    status: status,
    quadrant: quadrant,
    nextAction: nextAction,
    archived: false,
    missionStatementId: data.missionStatementId,
    focusAreaId: data.focusAreaId,
    sourceAppointmentRef: data.sourceAppointmentRef,
    updatedAt: _clock(),
    version: version,
    deleted: false,
  );

  static TaskData _toTaskData(TaskRecord record) => TaskData(
    title: record.title,
    description: record.description,
    dueDate: record.dueDate,
    location: record.location,
    priority: Priority.fromSqlName(record.priority),
    missionStatementId: record.missionStatementId,
    focusAreaId: record.focusAreaId,
    sourceAppointmentRef: record.sourceAppointmentRef,
  );

  static Task _toTask(TaskRecord record) => Task(
    id: record.id,
    title: record.title,
    description: record.description,
    dueDate: record.dueDate,
    location: record.location,
    priority: Priority.fromSqlName(record.priority),
    status: TaskStatus.fromSqlName(record.status),
    quadrant: switch (record.quadrant) {
      final quadrant? => CoveyQuadrant.fromSqlName(quadrant),
      null => null,
    },
    nextAction: record.nextAction,
    archived: record.archived,
    missionStatementId: record.missionStatementId,
    focusAreaId: record.focusAreaId,
    sourceAppointmentRef: record.sourceAppointmentRef,
  );

  static Subtask _toSubtask(SubtaskRecord record) => Subtask(
    id: record.id,
    taskId: record.taskId,
    title: record.title,
    status: TaskStatus.fromSqlName(record.status),
    position: record.position,
  );

  static ChecklistItem _toChecklistItem(ChecklistItemRecord record) =>
      ChecklistItem(
        id: record.id,
        taskId: record.taskId,
        text: record.content,
        done: record.done,
        position: record.position,
      );
}
