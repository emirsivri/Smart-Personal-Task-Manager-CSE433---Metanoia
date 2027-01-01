import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

class _RecordingListener implements GtdChangedListener, TaskChangedListener {
  var gtdChanges = 0;
  final tasks = <Task>[];

  @override
  void onGtdChanged() => gtdChanges++;

  @override
  void onTaskChanged(Task task) => tasks.add(task);
}

void main() {
  late DateTime now;
  late LocalDatabase database;
  late ChangeLog changeLog;
  late TaskRepository taskRecords;
  late InboxItemRepository inboxItems;
  late ContextRepository contexts;
  late TaskContextRepository taskContexts;
  late TaskManager tasks;
  late GTDService service;
  late _RecordingListener listener;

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
    now = DateTime.utc(2026, 12, 31, 12);
    DateTime clock() => now;
    var ids = 0;
    String nextId() => 'id-${++ids}';
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    taskRecords = TaskRepository(database, changeLog, clock: clock);
    inboxItems = InboxItemRepository(database, changeLog, clock: clock);
    contexts = ContextRepository(database, changeLog, clock: clock);
    taskContexts = TaskContextRepository(database, changeLog, clock: clock);
    final missions = MissionManager(
      ownerId: ownerId,
      missions: MissionRepository(database, changeLog, clock: clock),
      focusAreas: FocusAreaRepository(database, changeLog, clock: clock),
      tasks: taskRecords,
    );
    tasks = TaskManager(
      ownerId: ownerId,
      missions: missions,
      tasks: taskRecords,
      subtasks: SubtaskRepository(database, changeLog, clock: clock),
      checklistItems: ChecklistItemRepository(
        database,
        changeLog,
        clock: clock,
      ),
      clock: clock,
      idGenerator: nextId,
    );
    service = GTDService(
      ownerId: ownerId,
      tasks: tasks,
      inboxItems: inboxItems,
      contexts: contexts,
      taskContexts: taskContexts,
      clock: clock,
      idGenerator: nextId,
    );
    await insertUser(database);
    await insertOtherUser(database);
    await missions.saveMissionStatement('Live deliberately');
    await takeOutbox();
    listener = _RecordingListener();
    service.subscribe(listener);
    tasks.subscribe(listener);
  });

  tearDown(() => database.close());

  const missionTask = TaskData(
    title: 'Call the bank',
    priority: Priority.medium,
    missionStatementId: missionId,
  );

  /// Checks that [request] fails with [error], writes nothing and tells nobody.
  Future<void> expectRejected(
    Future<Object?> Function() request,
    Matcher error,
  ) async {
    await takeOutbox();
    final gtdChanges = listener.gtdChanges;
    await expectLater(request(), throwsA(error));
    expect(await takeOutbox(), isEmpty);
    expect(listener.gtdChanges, gtdChanges);
  }

  Future<List<String>> unprocessedIds() async => [
    for (final item in await service.getUnprocessedItems()) item.id,
  ];

  Future<List<String>> contextNames(String taskId) async => [
    for (final context in await service.getContextsForTask(taskId))
      context.name,
  ];

  final isInvalid = isA<GtdValidationException>();
  final isItemNotFound = isA<InboxItemNotFoundException>();
  final isContextNotFound = isA<ContextNotFoundException>();
  final isAlreadyProcessed = isA<InboxItemAlreadyProcessedException>();

  group('the Inbox', () {
    test('captures a thought', () async {
      final item = await service.captureInboxItem('  Call the bank ');

      expect(item.id, 'id-1');
      expect(item.text, 'Call the bank');
      expect(item.capturedOn, now);
      expect(item.processed, isFalse);
      final stored = (await service.getUnprocessedItems()).single;
      expect(stored.text, 'Call the bank');
      expect(stored.capturedOn, now);
      expect(await takeOutbox(), ['UPSERT inbox_item/id-1']);
      expect(listener.gtdChanges, 1);
    });

    test('rejects a blank text', () async {
      await expectRejected(() => service.captureInboxItem(' \n '), isInvalid);
    });

    test("lists the user's unprocessed items, oldest first", () async {
      await service.captureInboxItem('second');
      now = now.subtract(const Duration(hours: 1));
      await service.captureInboxItem('first');
      await inboxItems.save(inboxItem('done', processed: true));
      await inboxItems.save(inboxItem('foreign', owner: otherOwnerId));
      await inboxItems.save(inboxItem('deleted'));
      await service.deleteInboxItem('deleted');

      expect(
        [for (final i in await service.getUnprocessedItems()) i.text],
        ['first', 'second'],
      );
    });

    test('UC-4 5a: deletes an item that requires no action', () async {
      await service.captureInboxItem('Old idea');
      await takeOutbox();

      await service.deleteInboxItem('id-1');

      expect(await service.getUnprocessedItems(), isEmpty);
      expect(await tasks.findTasks(), isEmpty);
      expect(await takeOutbox(), ['DELETE inbox_item/id-1']);
      expect(listener.gtdChanges, 2);
      await expectRejected(
        () => service.deleteInboxItem('id-1'),
        isItemNotFound,
      );
    });

    test('does not delete items of others', () async {
      await inboxItems.save(inboxItem('foreign', owner: otherOwnerId));

      await expectRejected(
        () => service.deleteInboxItem('foreign'),
        isItemNotFound,
      );
    });
  });

  group('converting an item', () {
    setUp(() async {
      await inboxItems.save(inboxItem('item'));
      await contexts.save(contextRecord('home'));
      await contexts.save(contextRecord('phone', name: '@phone'));
      await takeOutbox();
    });

    test('creates a task with Contexts as Next Action', () async {
      final task = await service.convertToTask(
        'item',
        missionTask,
        contextIds: ['phone', 'home', 'phone'],
        markAsNextAction: true,
      );

      expect(task.title, 'Call the bank');
      expect(task.nextAction, isTrue);
      expect((await tasks.getTaskById(task.id))!.nextAction, isTrue);
      expect(await contextNames(task.id), ['@home', '@phone']);
      expect(await service.getUnprocessedItems(), isEmpty);
      expect((await inboxItems.findById('item'))!.processed, isTrue);
      expect(await takeOutbox(), [
        'UPSERT task/${task.id}',
        'UPSERT task_context/${task.id}:phone',
        'UPSERT task_context/${task.id}:home',
        'UPSERT task/${task.id}',
        'UPSERT inbox_item/item',
      ]);
      // Creation and marking both went through TaskManager.
      expect([for (final t in listener.tasks) t.nextAction], [false, true]);
      expect(listener.gtdChanges, 1);
    });

    test('needs neither Contexts nor the Next Action flag', () async {
      final task = await service.convertToTask('item', missionTask);

      expect(task.nextAction, isFalse);
      expect(await contextNames(task.id), isEmpty);
    });

    test('happens only once', () async {
      await service.convertToTask('item', missionTask);

      await expectRejected(
        () => service.convertToTask('item', missionTask),
        isAlreadyProcessed,
      );
      expect(await tasks.findTasks(), hasLength(1));
    });

    test('leaves the item unprocessed if the task is invalid', () async {
      for (final data in const [
        TaskData(
          title: ' ',
          priority: Priority.low,
          missionStatementId: missionId,
        ),
        TaskData(title: 'Call', priority: Priority.low),
        TaskData(
          title: 'Call',
          priority: Priority.low,
          missionStatementId: missionId,
          focusAreaId: 'area',
        ),
      ]) {
        await expectRejected(
          () => service.convertToTask('item', data, contextIds: ['home']),
          isA<TaskValidationException>(),
        );
      }
      expect(await unprocessedIds(), ['item']);
      expect(await tasks.findTasks(), isEmpty);
    });

    test('leaves the item unprocessed if a Context is invalid', () async {
      await contexts.save(contextRecord('foreign', owner: otherOwnerId));
      for (final id in ['unknown', 'foreign']) {
        await expectRejected(
          () => service.convertToTask(
            'item',
            missionTask,
            contextIds: ['home', id],
          ),
          isContextNotFound,
        );
      }
      expect(await unprocessedIds(), ['item']);
      expect(await tasks.findTasks(), isEmpty);
    });

    test('requires an item of the user', () async {
      await inboxItems.save(inboxItem('foreign', owner: otherOwnerId));
      for (final id in ['unknown', 'foreign']) {
        await expectRejected(
          () => service.convertToTask(id, missionTask),
          isItemNotFound,
        );
      }
    });
  });

  group('Contexts', () {
    test('are created and listed by name', () async {
      final work = await service.createContext(' @work ');
      await service.createContext('@Home');

      expect(work.name, '@work');
      expect(
        [for (final c in await service.getContexts()) c.name],
        ['@Home', '@work'],
      );
      expect(await takeOutbox(), [
        'UPSERT context/id-1',
        'UPSERT context/id-2',
      ]);
      expect(listener.gtdChanges, 2);
    });

    test('need a name that is unique per user, ignoring case', () async {
      await contexts.save(contextRecord('foreign', owner: otherOwnerId));
      await service.createContext('@home');

      for (final name in ['', '  ', '@home', ' @HOME ']) {
        await expectRejected(() => service.createContext(name), isInvalid);
      }
      expect(await service.getContexts(), hasLength(1));
    });

    test('are assigned to and removed from tasks', () async {
      final task = await tasks.createTask(missionTask);
      final other = await tasks.createTask(missionTask);
      final work = await service.createContext('@work');
      final home = await service.createContext('@home');
      await takeOutbox();
      listener.gtdChanges = 0;

      await service.assignContext(task.id, work.id);
      await service.assignContext(task.id, home.id);
      await service.assignContext(task.id, home.id);
      await service.assignContext(other.id, home.id);
      expect(await contextNames(task.id), ['@home', '@work']);
      final byTask = await service.getContextsByTask();
      expect(
        {
          for (final MapEntry(:key, :value) in byTask.entries)
            key: [for (final context in value) context.name],
        },
        {
          task.id: ['@home', '@work'],
          other.id: ['@home'],
        },
      );

      await service.removeContext(task.id, home.id);
      await service.removeContext(task.id, home.id);
      expect(await contextNames(task.id), ['@work']);
      expect(await contextNames(other.id), ['@home']);
      expect(await takeOutbox(), [
        'UPSERT task_context/${task.id}:${work.id}',
        'UPSERT task_context/${task.id}:${home.id}',
        'UPSERT task_context/${other.id}:${home.id}',
        'DELETE task_context/${task.id}:${home.id}',
      ]);
      expect(listener.gtdChanges, greaterThan(0));
    });

    test('of archived, unknown and foreign tasks cannot change', () async {
      await contexts.save(contextRecord('home'));
      await taskRecords.save(
        task('archived', status: 'Completed', archived: true),
      );
      await taskContexts.assign(
        taskId: 'archived',
        contextId: 'home',
        ownerId: ownerId,
      );
      await taskRecords.save(task('foreign').copyWith(ownerId: otherOwnerId));

      for (final change in [service.assignContext, service.removeContext]) {
        await expectRejected(
          () => change('archived', 'home'),
          isA<TaskStateException>(),
        );
        for (final id in ['unknown', 'foreign']) {
          await expectRejected(
            () => change(id, 'home'),
            isA<TaskNotFoundException>(),
          );
        }
      }
      expect(await contextNames('archived'), ['@home']);
    });

    test('must exist and belong to the user', () async {
      await contexts.save(contextRecord('foreign', owner: otherOwnerId));
      await taskRecords.save(task('task'));
      for (final change in [service.assignContext, service.removeContext]) {
        for (final id in ['unknown', 'foreign']) {
          await expectRejected(() => change('task', id), isContextNotFound);
        }
      }
    });
  });

  group('Next Actions', () {
    test('are marked and unmarked through TaskManager', () async {
      await taskRecords.save(task('task'));

      expect((await service.markNextAction('task')).nextAction, isTrue);
      expect((await service.getNextActions()).single.id, 'task');
      final unmarked = await service.markNextAction('task', nextAction: false);
      expect(unmarked.nextAction, isFalse);
      expect(await service.getNextActions(), isEmpty);
      expect(listener.tasks, hasLength(2));
      await expectRejected(
        () => service.markNextAction('unknown'),
        isA<TaskNotFoundException>(),
      );
    });

    test('leave out everything that cannot be worked on', () async {
      for (final (id, status, archived) in [
        ('open', 'NotStarted', false),
        ('started', 'InProgress', false),
        ('deferred', 'Deferred', false),
        ('completed', 'Completed', false),
        ('archived', 'Completed', true),
      ]) {
        await taskRecords.save(
          task(
            id,
            status: status,
            archived: archived,
          ).copyWith(nextAction: true),
        );
      }
      await taskRecords.save(task('unmarked'));
      await taskRecords.save(
        task('foreign').copyWith(ownerId: otherOwnerId, nextAction: true),
      );

      expect(
        [for (final t in await service.getNextActions()) t.id],
        ['open', 'started'],
      );
    });

    test('can be filtered by Context', () async {
      await contexts.save(contextRecord('home'));
      await contexts.save(contextRecord('work', name: '@work'));
      for (final id in ['a', 'b', 'c']) {
        await taskRecords.save(task(id).copyWith(nextAction: id != 'c'));
      }
      await service.assignContext('a', 'home');
      await service.assignContext('b', 'work');
      await service.assignContext('c', 'home');

      expect((await service.getNextActions('home')).single.id, 'a');
      expect((await service.getNextActions('work')).single.id, 'b');
      expect(await service.getNextActions('unknown'), isEmpty);
      expect(await service.getNextActions(), hasLength(2));
    });
  });
}
