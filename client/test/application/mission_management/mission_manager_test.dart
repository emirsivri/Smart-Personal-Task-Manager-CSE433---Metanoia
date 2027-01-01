import 'package:flutter_test/flutter_test.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../../support/records.dart';

void main() {
  late LocalDatabase database;
  late ChangeLog changeLog;
  late MissionRepository missions;
  late FocusAreaRepository focusAreas;
  late TaskRepository tasks;
  late DateTime now;
  late MissionManager manager;

  MissionManager managerOf(String owner, {required String idPrefix}) {
    var ids = 0;
    return MissionManager(
      ownerId: owner,
      missions: missions,
      focusAreas: focusAreas,
      tasks: tasks,
      clock: () => now,
      idGenerator: () => '$idPrefix${++ids}',
    );
  }

  setUp(() async {
    now = DateTime.utc(2026, 12, 31, 12);
    database = LocalDatabase.inMemory();
    changeLog = ChangeLog(database);
    missions = MissionRepository(database, changeLog, clock: () => now);
    focusAreas = FocusAreaRepository(database, changeLog, clock: () => now);
    tasks = TaskRepository(database, changeLog, clock: () => now);
    manager = managerOf(ownerId, idPrefix: 'id-');
    await insertUser(database);
  });

  tearDown(() => database.close());

  /// Returns the outbox as `OPERATION table/record` and empties it.
  Future<List<String>> takeOutbox() async {
    final changes = await changeLog.pending();
    await changeLog.markSent([for (final change in changes) change.changeId]);
    return [
      for (final change in changes)
        '${change.operation.sqlName} ${change.tableName}/${change.recordId}',
    ];
  }

  group('without a Mission Statement', () {
    test('there is nothing to read', () async {
      expect(await manager.getCurrentMissionStatement(), isNull);
      expect(await manager.getVersionHistory(), isEmpty);
      expect(await manager.getVersion(1), isNull);
      expect(await manager.getFocusAreas(), isEmpty);
    });

    test('Focus Areas cannot be added', () async {
      await expectLater(
        manager.addFocusArea('Health'),
        throwsA(isA<MissionNotFoundException>()),
      );

      expect(await manager.getFocusAreas(), isEmpty);
      expect(await takeOutbox(), isEmpty);
    });
  });

  group('Mission Statement', () {
    test('every edit creates a version and keeps the earlier ones', () async {
      final times = [
        for (var day = 1; day <= 3; day++) DateTime.utc(2027, 1, day),
      ];
      const texts = ['Live deliberately', 'Live and learn', 'Teach others'];

      for (var i = 0; i < 3; i++) {
        now = times[i];
        final saved = await manager.saveMissionStatement(texts[i]);
        final current = await manager.getCurrentMissionStatement();

        for (final statement in [saved, current!]) {
          expect(statement.id, ownerId);
          expect(statement.currentVersion, i + 1);
          expect(statement.currentText, texts[i]);
          expect(statement.lastUpdated, times[i]);
        }
        // The statement and its version are logged together.
        expect(await takeOutbox(), [
          'UPSERT mission_statement/$ownerId',
          'UPSERT mission_statement_version/id-${i + 1}',
        ]);
      }

      final history = await manager.getVersionHistory();
      expect([for (final version in history) version.versionNo], [1, 2, 3]);
      expect([for (final version in history) version.text], texts);
      expect([for (final version in history) version.createdAt], times);
    });

    test('UC-1 2a: an old version can be read without changing it', () async {
      await manager.saveMissionStatement('First');
      await manager.saveMissionStatement('Second');
      await takeOutbox();

      final first = await manager.getVersion(1);

      expect(first!.id, 'id-1');
      expect(first.missionStatementId, ownerId);
      expect(first.versionNo, 1);
      expect(first.text, 'First');
      expect(await manager.getVersion(0), isNull);
      expect(await manager.getVersion(3), isNull);
      expect((await manager.getCurrentMissionStatement())!.currentVersion, 2);
      expect(await takeOutbox(), isEmpty);
    });

    test('surrounding whitespace is removed', () async {
      final saved = await manager.saveMissionStatement('  Live\nwell \n');

      expect(saved.currentText, 'Live\nwell');
      expect((await manager.getVersion(1))!.text, 'Live\nwell');
    });

    test('a failed save leaves the current version in place', () async {
      await manager.saveMissionStatement('First');
      await takeOutbox();
      // Generates the id of the existing version again.
      final faulty = managerOf(ownerId, idPrefix: 'id-');

      await expectLater(
        faulty.saveMissionStatement('Second'),
        throwsStateError,
      );

      final current = await manager.getCurrentMissionStatement();
      expect(current!.currentVersion, 1);
      expect(current.currentText, 'First');
      expect(await takeOutbox(), isEmpty);
    });

    for (final blank in ['', ' \t\n ']) {
      test('UC-1 3a: "${Uri.encodeComponent(blank)}" is rejected', () async {
        await expectLater(
          manager.saveMissionStatement(blank),
          throwsA(isA<MissionValidationException>()),
        );
        expect(await missions.findAll(includeDeleted: true), isEmpty);
        expect(await manager.getVersionHistory(), isEmpty);
        expect(await takeOutbox(), isEmpty);

        await manager.saveMissionStatement('First');
        await takeOutbox();
        await expectLater(
          manager.saveMissionStatement(blank),
          throwsA(isA<MissionValidationException>()),
        );
        final current = await manager.getCurrentMissionStatement();
        expect(current!.currentVersion, 1);
        expect(current.currentText, 'First');
        expect(await manager.getVersionHistory(), hasLength(1));
        expect(await takeOutbox(), isEmpty);
      });
    }
  });

  group('Focus Areas', () {
    setUp(() async {
      await manager.saveMissionStatement('Live deliberately');
      await takeOutbox();
    });

    test('can be added, listed and found', () async {
      final health = await manager.addFocusArea(' Health ', ' Stay fit ');
      final family = await manager.addFocusArea('Family');

      expect(health.id, 'id-2');
      expect(health.missionStatementId, ownerId);
      expect(health.name, 'Health');
      expect(health.description, 'Stay fit');
      expect(family.description, '');

      final found = await manager.getFocusAreaById(health.id);
      expect(found!.missionStatementId, ownerId);
      expect(found.name, 'Health');
      expect(found.description, 'Stay fit');
      expect([
        for (final area in await manager.getFocusAreas()) area.name,
      ], unorderedEquals(['Health', 'Family']));
      expect(await takeOutbox(), [
        'UPSERT focus_area/${health.id}',
        'UPSERT focus_area/${family.id}',
      ]);
    });

    test('can be renamed', () async {
      final area = await manager.addFocusArea('Health', 'Stay fit');
      await takeOutbox();

      final renamed = await manager.renameFocusArea(area.id, ' Fitness ');

      final stored = await manager.getFocusAreaById(area.id);
      for (final result in [renamed, stored!]) {
        expect(result.id, area.id);
        expect(result.name, 'Fitness');
        expect(result.description, 'Stay fit');
      }
      expect(await takeOutbox(), ['UPSERT focus_area/${area.id}']);
    });

    test('need a name', () async {
      final area = await manager.addFocusArea('Health');
      await takeOutbox();

      for (final blank in ['', ' \t\n ']) {
        await expectLater(
          manager.addFocusArea(blank),
          throwsA(isA<MissionValidationException>()),
        );
        await expectLater(
          manager.renameFocusArea(area.id, blank),
          throwsA(isA<MissionValidationException>()),
        );
      }

      expect((await manager.getFocusAreas()).single.name, 'Health');
      expect(await takeOutbox(), isEmpty);
    });

    test('must exist to be renamed or removed', () async {
      final notFound = throwsA(
        isA<FocusAreaNotFoundException>().having(
          (e) => e.focusAreaId,
          'focusAreaId',
          'unknown',
        ),
      );

      expect(await manager.getFocusAreaById('unknown'), isNull);
      await expectLater(manager.renameFocusArea('unknown', 'X'), notFound);
      await expectLater(manager.removeFocusArea('unknown'), notFound);
      expect(await takeOutbox(), isEmpty);
    });

    test('can be removed when unused', () async {
      final area = await manager.addFocusArea('Health');
      await takeOutbox();

      await manager.removeFocusArea(area.id);

      expect(await manager.getFocusAreaById(area.id), isNull);
      expect(await manager.getFocusAreas(), isEmpty);
      expect(await takeOutbox(), ['DELETE focus_area/${area.id}']);
      await expectLater(
        manager.removeFocusArea(area.id),
        throwsA(isA<FocusAreaNotFoundException>()),
      );
    });

    test('of another user are out of reach', () async {
      final area = await manager.addFocusArea('Health');
      await takeOutbox();
      final other = managerOf('another-user', idPrefix: 'other-');

      expect(await other.getCurrentMissionStatement(), isNull);
      expect(await other.getFocusAreas(), isEmpty);
      expect(await other.getFocusAreaById(area.id), isNull);
      await expectLater(
        other.removeFocusArea(area.id),
        throwsA(isA<FocusAreaNotFoundException>()),
      );
      expect(await takeOutbox(), isEmpty);
    });
  });

  group('UC-1 4a: removing a Focus Area', () {
    late String areaId;

    setUp(() async {
      await manager.saveMissionStatement('Live deliberately');
      areaId = (await manager.addFocusArea('Health')).id;
    });

    Future<void> expectBlocked({required int activeTaskCount}) async {
      await takeOutbox();
      await expectLater(
        manager.removeFocusArea(areaId),
        throwsA(
          isA<FocusAreaInUseException>()
              .having((e) => e.focusAreaId, 'focusAreaId', areaId)
              .having(
                (e) => e.activeTaskCount,
                'activeTaskCount',
                activeTaskCount,
              ),
        ),
      );
      expect(await manager.getFocusAreaById(areaId), isNotNull);
      expect(await takeOutbox(), isEmpty);
    }

    Future<void> expectRemoved() async {
      await takeOutbox();
      await manager.removeFocusArea(areaId);
      expect(await manager.getFocusAreaById(areaId), isNull);
      final tombstone = await focusAreas.findById(areaId, includeDeleted: true);
      expect(tombstone!.deleted, isTrue);
      expect(await takeOutbox(), ['DELETE focus_area/$areaId']);
    }

    for (final status in ['NotStarted', 'InProgress', 'Deferred']) {
      test('is blocked by a task that is $status', () async {
        await tasks.save(task('task', status: status, focusAreaId: areaId));

        await expectBlocked(activeTaskCount: 1);
      });
    }

    test('counts only the active tasks', () async {
      await tasks.save(task('a', focusAreaId: areaId));
      await tasks.save(task('b', status: 'Deferred', focusAreaId: areaId));
      await tasks.save(task('c', status: 'Completed', focusAreaId: areaId));

      await expectBlocked(activeTaskCount: 2);
    });

    test('is possible when its tasks are completed', () async {
      await tasks.save(task('task', status: 'Completed', focusAreaId: areaId));

      await expectRemoved();
      expect((await tasks.findById('task'))!.focusAreaId, areaId);
    });

    test('is possible when its tasks are archived', () async {
      await tasks.save(
        task('task', status: 'Completed', archived: true, focusAreaId: areaId),
      );

      await expectRemoved();
    });

    test('is possible when its tasks are deleted', () async {
      await tasks.save(task('task', focusAreaId: areaId));
      await tasks.delete('task');

      await expectRemoved();
    });

    test('ignores active tasks linked elsewhere', () async {
      final other = await manager.addFocusArea('Family');
      await tasks.save(task('of-mission'));
      await tasks.save(task('of-other-area', focusAreaId: other.id));

      await expectRemoved();
    });
  });

  test('ids are UUIDs and times are UTC by default', () async {
    final before = DateTime.now();
    final defaults = MissionManager(
      ownerId: ownerId,
      missions: missions,
      focusAreas: focusAreas,
      tasks: tasks,
    );

    final statement = await defaults.saveMissionStatement('Live deliberately');
    final area = await defaults.addFocusArea('Health');

    expect(statement.lastUpdated.isUtc, isTrue);
    expect(statement.lastUpdated.isBefore(before), isFalse);
    expect(area.id, matches(RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-')));
  });
}
