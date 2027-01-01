import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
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
    required this.progressService,
    required this.weeklyReviewService,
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
    final focusAreas = FocusAreaRepository(database, changeLog);
    final tasks = TaskRepository(database, changeLog);
    final missionManager = MissionManager(
      ownerId: ownerId,
      missions: MissionRepository(database, changeLog),
      focusAreas: focusAreas,
      tasks: tasks,
    );
    final taskManager = TaskManager(
      ownerId: ownerId,
      missions: missionManager,
      tasks: tasks,
      subtasks: SubtaskRepository(database, changeLog),
      checklistItems: ChecklistItemRepository(database, changeLog),
    );
    final gtdService = GTDService(
      ownerId: ownerId,
      tasks: taskManager,
      inboxItems: InboxItemRepository(database, changeLog),
      contexts: ContextRepository(database, changeLog),
      taskContexts: TaskContextRepository(database, changeLog),
    );
    final progressService = ProgressService(
      ownerId: ownerId,
      tasks: taskManager,
      entries: TimeSpentEntryRepository(database, changeLog),
      focusAreas: focusAreas,
    );
    return AppServices._(
      database,
      missionManager: missionManager,
      taskManager: taskManager,
      prioritizationService: PrioritizationService(tasks: taskManager),
      gtdService: gtdService,
      progressService: progressService,
      weeklyReviewService: WeeklyReviewService(
        ownerId: ownerId,
        gtd: gtdService,
        tasks: taskManager,
        progress: progressService,
        missions: missionManager,
        accounts: UserAccountRepository(database, changeLog),
        reminders: const ReviewReminderScheduler(NoOpNotificationScheduler()),
      ),
    );
  }

  final LocalDatabase _database;
  final MissionManager missionManager;
  final TaskManager taskManager;
  final PrioritizationService prioritizationService;
  final GTDService gtdService;
  final ProgressService progressService;
  final WeeklyReviewService weeklyReviewService;

  Future<void> dispose() {
    progressService.dispose();
    return _database.close();
  }
}
