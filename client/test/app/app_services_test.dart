import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

import '../support/app_harness.dart';
import '../support/in_memory_secure_key_store.dart';

void main() {
  test('all data is still there after a restart', () async {
    final directory = await Directory.systemTemp.createTemp('sptm_test');
    addTearDown(() => directory.delete(recursive: true));
    final keyStore = InMemorySecureKeyStore();
    Future<AppServices> start() async => AppServices.forDatabase(
      await LocalDatabase.open(
        file: File(p.join(directory.path, 'sptm.db')),
        keyStore: keyStore,
      ),
      keyStore: keyStore,
    );

    final first = await start();
    await first.missionManager.saveMissionStatement('Live well');
    final area = await first.missionManager.addFocusArea('Health');
    final task = await createTask(
      first,
      'Run',
      focusAreaId: area.id,
      quadrant: CoveyQuadrant.q2,
    );
    await first.taskManager.addChecklistItem(task.id, 'Shoes');
    final home = await first.gtdService.createContext('@home');
    await first.gtdService.assignContext(task.id, home.id);
    await first.gtdService.markNextAction(task.id);
    await first.gtdService.captureInboxItem('Call the bank');
    await first.progressService.addTimeSpentEntry(
      task.id,
      DateTime.now(),
      const Duration(minutes: 90),
    );
    await first.dispose();

    final second = await start();
    addTearDown(second.dispose);
    final statement = await second.missionManager.getCurrentMissionStatement();
    expect(statement!.currentText, 'Live well');
    expect((await second.missionManager.getFocusAreas()).single.id, area.id);
    final view = await second.prioritizationService.getQuadrantView();
    expect(view[CoveyQuadrant.q2]!.single.title, 'Run');
    final items = await second.taskManager.getChecklistItems(task.id);
    expect(items.single.text, 'Shoes');
    final report = await second.progressService.generateReport(
      ReportPeriod.day,
    );
    expect(report.timePerFocusArea, {area.id: const Duration(minutes: 90)});
    final gtd = second.gtdService;
    expect((await gtd.getNextActions(home.id)).single.id, task.id);
    expect((await gtd.getUnprocessedItems()).single.text, 'Call the bank');
  });
}
