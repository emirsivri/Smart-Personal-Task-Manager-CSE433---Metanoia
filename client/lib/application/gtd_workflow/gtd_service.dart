import 'package:sptm_client/application/gtd_workflow/context.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_changed_listener.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_exceptions.dart';
import 'package:sptm_client/application/gtd_workflow/inbox_item.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:uuid/uuid.dart';

/// Facade of `GTDWorkflow`: the Inbox, Contexts and Next Actions of one user
/// (FR-4, UC-4).
///
/// Records of other users are treated as if they did not exist. Unknown tasks
/// cause a [TaskNotFoundException], and changing archived ones a
/// [TaskStateException].
///
/// The SDD operation `captureByVoice` is added together with
/// `VoiceInputService` (roadmap task 4.3).
class GTDService {
  GTDService({
    required this._ownerId,
    required this._tasks,
    required this._inboxItems,
    required this._contexts,
    required this._taskContexts,
    this._clock = _utcNow,
    this._idGenerator = _uuid,
  });

  final String _ownerId;
  final TaskManager _tasks;
  final InboxItemRepository _inboxItems;
  final ContextRepository _contexts;
  final TaskContextRepository _taskContexts;
  final DateTime Function() _clock;
  final String Function() _idGenerator;
  final _listeners = <GtdChangedListener>{};

  static DateTime _utcNow() => DateTime.now().toUtc();

  static String _uuid() => const Uuid().v4();

  void subscribe(GtdChangedListener listener) => _listeners.add(listener);

  void unsubscribe(GtdChangedListener listener) => _listeners.remove(listener);

  /// Throws [GtdValidationException] if [text] is blank.
  Future<InboxItem> captureInboxItem(String text) async {
    final now = _clock();
    final record = InboxItemRecord(
      id: _idGenerator(),
      ownerId: _ownerId,
      content: _requireText(text, 'An Inbox item'),
      capturedOn: now.toUtc(),
      processed: false,
      updatedAt: now,
      version: 0,
      deleted: false,
    );
    await _inboxItems.save(record);
    _notify();
    return _toInboxItem(record);
  }

  /// Returns the items that still have to be processed, oldest first.
  Future<List<InboxItem>> getUnprocessedItems() async => [
    for (final record in await _inboxItems.findAll(
      filter: InboxItemRecordFilter(ownerId: _ownerId, unprocessedOnly: true),
    ))
      _toInboxItem(record),
  ];

  /// Creates a Task from the item, which then counts as processed.
  ///
  /// The item stays unprocessed and no task is created if the item, [data] or
  /// one of the [contextIds] is invalid. Invalid [data] causes a
  /// [TaskValidationException].
  Future<Task> convertToTask(
    String itemId,
    TaskData data, {
    List<String> contextIds = const [],
    bool markAsNextAction = false,
  }) async {
    final item = await _requireInboxItem(itemId);
    if (item.processed) {
      throw InboxItemAlreadyProcessedException(itemId);
    }
    for (final contextId in contextIds) {
      await _requireContext(contextId);
    }

    var task = await _tasks.createTask(data);
    for (final contextId in contextIds) {
      await _assign(task.id, contextId);
    }
    if (markAsNextAction) {
      task = await _tasks.setNextAction(task.id, true);
    }
    await _inboxItems.save(item.copyWith(processed: true));
    _notify();
    return task;
  }

  /// Deletes an item that requires no action (UC-4 5a).
  Future<void> deleteInboxItem(String itemId) async {
    await _requireInboxItem(itemId);
    await _inboxItems.delete(itemId);
    _notify();
  }

  /// Throws [GtdValidationException] if [name] is blank or, ignoring case,
  /// already in use.
  Future<Context> createContext(String name) async {
    final validName = _requireText(name, 'The name of a Context');
    for (final existing in await getContexts()) {
      if (existing.name.toLowerCase() == validName.toLowerCase()) {
        throw GtdValidationException(
          'There already is a Context named "${existing.name}".',
        );
      }
    }
    final record = ContextRecord(
      id: _idGenerator(),
      ownerId: _ownerId,
      name: validName,
      updatedAt: _clock(),
      version: 0,
      deleted: false,
    );
    await _contexts.save(record);
    _notify();
    return _toContext(record);
  }

  /// Returns the Contexts by name.
  Future<List<Context>> getContexts() async => [
    for (final record in await _contexts.findAll(filter: _ownerId))
      _toContext(record),
  ];

  /// Returns the Contexts of the task by name.
  Future<List<Context>> getContextsForTask(String taskId) async {
    final contextIds = await _taskContexts.findContextIdsForTask(taskId);
    return [
      for (final context in await getContexts())
        if (contextIds.contains(context.id)) context,
    ];
  }

  /// Returns the Contexts of all tasks by task id, for lists of tasks. Tasks
  /// without Contexts are left out.
  Future<Map<String, List<Context>>> getContextsByTask() async {
    final contexts = await getContexts();
    final links = await _taskContexts.findContextIdsByTask(_ownerId);
    return {
      for (final MapEntry(key: taskId, value: contextIds) in links.entries)
        taskId: [
          for (final context in contexts)
            if (contextIds.contains(context.id)) context,
        ],
    };
  }

  /// Does nothing if the Context is already assigned to the task.
  Future<void> assignContext(String taskId, String contextId) async {
    await _requireEditableTask(taskId);
    await _requireContext(contextId);
    await _assign(taskId, contextId);
    _notify();
  }

  /// Does nothing if the Context is not assigned to the task.
  Future<void> removeContext(String taskId, String contextId) async {
    await _requireEditableTask(taskId);
    await _requireContext(contextId);
    await _taskContexts.unassign(taskId: taskId, contextId: contextId);
    _notify();
  }

  Future<Task> markNextAction(String taskId, {bool nextAction = true}) =>
      _tasks.setNextAction(taskId, nextAction);

  /// Returns the tasks that can be worked on next, optionally only those with
  /// the given Context. Completed, deferred and archived tasks are left out
  /// even if they are marked (UC-4, UC-6 5a).
  Future<List<Task>> getNextActions([String? contextId]) async => [
    for (final task in await _tasks.findTasks(TaskFilter(contextId: contextId)))
      if (task.nextAction &&
          !task.archived &&
          task.status != TaskStatus.completed &&
          task.status != TaskStatus.deferred)
        task,
  ];

  Future<void> _assign(String taskId, String contextId) => _taskContexts.assign(
    taskId: taskId,
    contextId: contextId,
    ownerId: _ownerId,
  );

  Future<InboxItemRecord> _requireInboxItem(String id) async {
    final record = await _inboxItems.findById(id);
    if (record == null || record.ownerId != _ownerId) {
      throw InboxItemNotFoundException(id);
    }
    return record;
  }

  Future<void> _requireContext(String id) async {
    final record = await _contexts.findById(id);
    if (record == null || record.ownerId != _ownerId) {
      throw ContextNotFoundException(id);
    }
  }

  Future<void> _requireEditableTask(String id) async {
    final task = await _tasks.getTaskById(id);
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    if (task.archived) {
      throw const TaskStateException('Archived tasks cannot be changed.');
    }
  }

  /// Returns [value] without surrounding whitespace.
  static String _requireText(String value, String subject) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw GtdValidationException('$subject must not be empty.');
    }
    return trimmed;
  }

  void _notify() {
    for (final listener in _listeners.toList()) {
      listener.onGtdChanged();
    }
  }

  static InboxItem _toInboxItem(InboxItemRecord record) => InboxItem(
    id: record.id,
    text: record.content,
    capturedOn: record.capturedOn,
    processed: record.processed,
  );

  static Context _toContext(ContextRecord record) =>
      Context(id: record.id, name: record.name);
}
