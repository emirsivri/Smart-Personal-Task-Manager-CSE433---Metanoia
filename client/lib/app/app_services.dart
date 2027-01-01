import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/infrastructure/cloud_sync/cloud_sync.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sptm_client/infrastructure/platform_services/platform_services.dart';

/// The single, shared instances of the Application facades.
///
/// All but [authService] work for the owner of the local data. They are
/// replaced when a login or logout changes the owner.
class AppServices implements AuthChangedListener {
  AppServices._(
    this._database, {
    required this._changeLog,
    required this._accounts,
    required this._api,
    required this._syncEngine,
    required this.authService,
  }) {
    _ownerId = authService.ownerId;
    _createFacades();
    authService.subscribe(this);
  }

  /// Opens the encrypted database of this device and continues the session of
  /// the last start, if there is one.
  ///
  /// Throws a [LocalDatabaseUnavailableException] if it cannot be decrypted.
  static Future<AppServices> open() async {
    final directory = await getApplicationSupportDirectory();
    const keyStore = FlutterSecureKeyStore();
    final database = await LocalDatabase.open(
      file: File(p.join(directory.path, 'sptm.db')),
      keyStore: keyStore,
    );
    try {
      return await AppServices.forDatabase(database, keyStore: keyStore);
    } on Object {
      await database.close();
      rethrow;
    }
  }

  /// Wires the facades to [database], which [dispose] will close.
  static Future<AppServices> forDatabase(
    LocalDatabase database, {
    required SecureKeyStore keyStore,
    http.Client? httpClient,
    ConnectivityMonitor? connectivity,
    GoogleIdTokenProvider? googleIdTokens,
  }) async {
    final changeLog = ChangeLog(database);
    final accounts = UserAccountRepository(database, changeLog);
    final api = ApiClient(keyStore: keyStore, httpClient: httpClient);
    final syncEngine = SyncEngine(
      database: database,
      changeLog: changeLog,
      api: api,
      connectivity: connectivity ?? DefaultConnectivityMonitor(),
    );
    final authService = AuthService(
      accounts: accounts,
      changeLog: changeLog,
      api: api,
      sync: syncEngine,
      googleIdTokens: googleIdTokens,
    );
    try {
      await authService.restoreSession();
    } on Object {
      syncEngine.dispose();
      api.close();
      rethrow;
    }
    return AppServices._(
      database,
      changeLog: changeLog,
      accounts: accounts,
      api: api,
      syncEngine: syncEngine,
      authService: authService,
    );
  }

  final LocalDatabase _database;
  final ChangeLog _changeLog;
  final UserAccountRepository _accounts;
  final ApiClient _api;
  final SyncEngine _syncEngine;
  final AuthService authService;

  late String _ownerId;
  late MissionManager missionManager;
  late TaskManager taskManager;
  late PrioritizationService prioritizationService;
  late GTDService gtdService;
  late ProgressService progressService;
  late WeeklyReviewService weeklyReviewService;

  void _createFacades() {
    final focusAreas = FocusAreaRepository(_database, _changeLog);
    final tasks = TaskRepository(_database, _changeLog);
    missionManager = MissionManager(
      ownerId: _ownerId,
      missions: MissionRepository(_database, _changeLog),
      focusAreas: focusAreas,
      tasks: tasks,
    );
    taskManager = TaskManager(
      ownerId: _ownerId,
      missions: missionManager,
      tasks: tasks,
      subtasks: SubtaskRepository(_database, _changeLog),
      checklistItems: ChecklistItemRepository(_database, _changeLog),
    );
    prioritizationService = PrioritizationService(tasks: taskManager);
    gtdService = GTDService(
      ownerId: _ownerId,
      tasks: taskManager,
      inboxItems: InboxItemRepository(_database, _changeLog),
      contexts: ContextRepository(_database, _changeLog),
      taskContexts: TaskContextRepository(_database, _changeLog),
    );
    progressService = ProgressService(
      ownerId: _ownerId,
      tasks: taskManager,
      entries: TimeSpentEntryRepository(_database, _changeLog),
      focusAreas: focusAreas,
    );
    weeklyReviewService = WeeklyReviewService(
      ownerId: _ownerId,
      gtd: gtdService,
      tasks: taskManager,
      progress: progressService,
      missions: missionManager,
      accounts: _accounts,
      reminders: const ReviewReminderScheduler(NoOpNotificationScheduler()),
    );
  }

  @override
  void onAuthChanged() {
    if (authService.ownerId != _ownerId) {
      _ownerId = authService.ownerId;
      progressService.dispose();
      _createFacades();
    }
  }

  @override
  void onSyncCompleted(SyncResult result) {}

  Future<void> dispose() {
    authService.dispose();
    _syncEngine.dispose();
    _api.close();
    progressService.dispose();
    return _database.close();
  }
}
