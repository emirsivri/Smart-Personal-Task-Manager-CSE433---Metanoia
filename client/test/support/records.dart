import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

const ownerId = '00000000-0000-4000-8000-000000000001';

/// A Mission Statement shares its id with its owner.
const missionId = ownerId;

/// Creation time of all test records.
final createdAt = DateTime.utc(2026, 12, 1, 9);

const otherOwnerId = '00000000-0000-4000-8000-000000000002';

Future<void> insertOtherUser(LocalDatabase database) => database
    .into(database.userAccounts)
    .insert(
      UserAccountsCompanion.insert(
        id: otherOwnerId,
        name: 'Grace',
        email: 'grace@example.com',
        authProvider: 'LOCAL',
        updatedAt: createdAt,
      ),
    );

Future<void> insertUser(LocalDatabase database) => database
    .into(database.userAccounts)
    .insert(
      UserAccountsCompanion.insert(
        id: ownerId,
        name: 'Ada',
        email: 'ada@example.com',
        authProvider: 'LOCAL',
        updatedAt: createdAt,
      ),
    );

/// Inserts the user and Mission Statement that other records refer to,
/// bypassing the outbox.
Future<void> insertUserAndMission(LocalDatabase database) async {
  await insertUser(database);
  await database.into(database.missionStatements).insert(missionStatement());
}

MissionStatementRecord missionStatement({int currentVersion = 1}) =>
    MissionStatementRecord(
      id: missionId,
      ownerId: ownerId,
      currentVersion: currentVersion,
      lastUpdated: createdAt,
      updatedAt: createdAt,
      version: 0,
      deleted: false,
    );

MissionStatementVersionRecord missionVersion(
  String id, {
  int versionNo = 1,
  String content = 'Live deliberately',
}) => MissionStatementVersionRecord(
  id: id,
  ownerId: ownerId,
  missionStatementId: missionId,
  versionNo: versionNo,
  content: content,
  createdAt: createdAt,
  updatedAt: createdAt,
  version: 0,
  deleted: false,
);

FocusAreaRecord focusArea(String id, {String name = 'Health'}) =>
    FocusAreaRecord(
      id: id,
      ownerId: ownerId,
      missionStatementId: missionId,
      name: name,
      description: '',
      updatedAt: createdAt,
      version: 0,
      deleted: false,
    );

/// Linked to the Mission Statement unless [focusAreaId] is given.
TaskRecord task(
  String id, {
  String title = 'Write report',
  String status = 'NotStarted',
  bool archived = false,
  DateTime? dueDate,
  String? focusAreaId,
  int version = 0,
}) => TaskRecord(
  id: id,
  ownerId: ownerId,
  title: title,
  description: '',
  dueDate: dueDate,
  priority: 'Medium',
  status: status,
  nextAction: false,
  archived: archived,
  missionStatementId: focusAreaId == null ? missionId : null,
  focusAreaId: focusAreaId,
  updatedAt: createdAt,
  version: version,
  deleted: false,
);

SubtaskRecord subtask(String id, String taskId, {int position = 0}) =>
    SubtaskRecord(
      id: id,
      ownerId: ownerId,
      taskId: taskId,
      title: 'Outline',
      status: 'NotStarted',
      position: position,
      updatedAt: createdAt,
      version: 0,
      deleted: false,
    );

InboxItemRecord inboxItem(
  String id, {
  String owner = ownerId,
  DateTime? capturedOn,
  bool processed = false,
}) => InboxItemRecord(
  id: id,
  ownerId: owner,
  content: 'Call the bank',
  capturedOn: capturedOn ?? createdAt,
  processed: processed,
  updatedAt: createdAt,
  version: 0,
  deleted: false,
);

ContextRecord contextRecord(
  String id, {
  String owner = ownerId,
  String name = '@home',
}) => ContextRecord(
  id: id,
  ownerId: owner,
  name: name,
  updatedAt: createdAt,
  version: 0,
  deleted: false,
);

TimeSpentEntryRecord timeSpentEntry(
  String id,
  String taskId, {
  String owner = ownerId,
  DateTime? date,
  int minutes = 30,
}) => TimeSpentEntryRecord(
  id: id,
  ownerId: owner,
  taskId: taskId,
  date: date ?? DateTime.utc(2026, 12, 1),
  durationMinutes: minutes,
  updatedAt: createdAt,
  version: 0,
  deleted: false,
);

ChecklistItemRecord checklistItem(
  String id,
  String taskId, {
  int position = 0,
}) => ChecklistItemRecord(
  id: id,
  ownerId: ownerId,
  taskId: taskId,
  content: 'Check figures',
  done: false,
  position: position,
  updatedAt: createdAt,
  version: 0,
  deleted: false,
);
