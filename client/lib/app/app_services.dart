import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sptm_client/infrastructure/platform_services/platform_services.dart';

/// The single, shared instances of the Application facades.
class AppServices {
  AppServices._(
    this._database, {
    required this.missionManager,
    required this.taskManager,
    required this.prioritizationService,
    required this.gtdService,
  });

  /// Opens the encrypted database of this device.
  ///
  /// Throws a [LocalDatabaseUnavailableException] if it cannot be decrypted.
  static Future<AppServices> open() async {
    final directory = await getApplicationSupportDirectory();
    final database = await LocalDatabase.open(
      file: File(p.join(directory.path, 'sptm.db')),
      keyStore: FlutterSecureKeyStore(),
    );
    try {
      return await AppServices.forDatabase(database);
    } on Object {
      await database.close();
      rethrow;
    }
  }

  /// Wires the facades to [database], which [dispose] will close.
  static Future<AppServices> forDatabase(LocalDatabase database) async {
    final ownerId = await ensureLocalUser(database);
    final changeLog = ChangeLog(database);
    final tasks = TaskRepository(database, changeLog);
    final missionManager = MissionManager(
      ownerId: ownerId,
      missions: MissionRepository(database, changeLog),
      focusAreas: FocusAreaRepository(database, changeLog),
      tasks: tasks,
    );
    final taskManager = TaskManager(
      ownerId: ownerId,
      missions: missionManager,
      tasks: tasks,
      subtasks: SubtaskRepository(database, changeLog),
      checklistItems: ChecklistItemRepository(database, changeLog),
    );
    return AppServices._(
      database,
      missionManager: missionManager,
      taskManager: taskManager,
      prioritizationService: PrioritizationService(tasks: taskManager),
      gtdService: GTDService(
        ownerId: ownerId,
        tasks: taskManager,
        inboxItems: InboxItemRepository(database, changeLog),
        contexts: ContextRepository(database, changeLog),
        taskContexts: TaskContextRepository(database, changeLog),
      ),
    );
  }

  final LocalDatabase _database;
  final MissionManager missionManager;
  final TaskManager taskManager;
  final PrioritizationService prioritizationService;
  final GTDService gtdService;

  Future<void> dispose() => _database.close();
}
