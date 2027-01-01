import 'package:sptm_client/application/mission_management/focus_area.dart';
import 'package:sptm_client/application/mission_management/mission_exceptions.dart';
import 'package:sptm_client/application/mission_management/mission_statement.dart';
import 'package:sptm_client/application/mission_management/mission_statement_version.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:uuid/uuid.dart';

/// Facade of `MissionManagement`: the Mission Statement of one user, its
/// version history and its Focus Areas (FR-1, UC-1).
class MissionManager {
  MissionManager({
    required this._ownerId,
    required this._missions,
    required this._focusAreas,
    required this._tasks,
    this._clock = _utcNow,
    this._idGenerator = _uuid,
  });

  /// The stored name of `TaskStatus.Completed`. `TaskManagement` depends on
  /// this subsystem, so its enumeration cannot be used here.
  static const _completed = 'Completed';

  /// Also the id of the user's Mission Statement.
  final String _ownerId;
  final MissionRepository _missions;
  final FocusAreaRepository _focusAreas;
  final TaskRepository _tasks;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  static DateTime _utcNow() => DateTime.now().toUtc();

  static String _uuid() => const Uuid().v4();

  /// Saves [text] as a new version; earlier versions stay in the history.
  ///
  /// Throws [MissionValidationException] if [text] is blank.
  Future<MissionStatement> saveMissionStatement(String text) async {
    final content = _requireText(text, 'The Mission Statement');
    final existing = await _missions.findById(_ownerId);
    final now = _clock();
    // Another device may have added versions after the current one.
    final versionNo = await _missions.findMaxVersionNo(_ownerId) + 1;
    final statement =
        existing?.copyWith(currentVersion: versionNo, lastUpdated: now) ??
        MissionStatementRecord(
          id: _ownerId,
          ownerId: _ownerId,
          currentVersion: versionNo,
          lastUpdated: now,
          updatedAt: now,
          version: 0,
          deleted: false,
        );
    await _missions.saveWithVersion(
      statement,
      MissionStatementVersionRecord(
        id: _idGenerator(),
        ownerId: _ownerId,
        missionStatementId: statement.id,
        versionNo: statement.currentVersion,
        content: content,
        createdAt: now,
        updatedAt: now,
        version: 0,
        deleted: false,
      ),
    );
    return _toMissionStatement(statement, content);
  }

  /// Returns null if the user has not written a Mission Statement yet.
  Future<MissionStatement?> getCurrentMissionStatement() async {
    final statement = await _missions.findById(_ownerId);
    if (statement == null) {
      return null;
    }
    final versions = await _missions.findVersions(statement.id);
    final current = versions.firstWhere(
      (version) => version.versionNo == statement.currentVersion,
    );
    return _toMissionStatement(statement, current.content);
  }

  /// Returns all versions, oldest first.
  Future<List<MissionStatementVersion>> getVersionHistory() async => [
    for (final version in await _missions.findVersions(_ownerId))
      MissionStatementVersion(
        id: version.id,
        missionStatementId: version.missionStatementId,
        versionNo: version.versionNo,
        text: version.content,
        createdAt: version.createdAt,
      ),
  ];

  /// Returns null if there is no such version.
  Future<MissionStatementVersion?> getVersion(int versionNo) async {
    for (final version in await getVersionHistory()) {
      if (version.versionNo == versionNo) {
        return version;
      }
    }
    return null;
  }

  Future<List<FocusArea>> getFocusAreas() async => [
    for (final record in await _focusAreas.findAll(filter: _ownerId))
      _toFocusArea(record),
  ];

  /// Returns null if the user has no such Focus Area.
  Future<FocusArea?> getFocusAreaById(String id) async {
    final record = await _findFocusArea(id);
    return record == null ? null : _toFocusArea(record);
  }

  /// Throws [MissionValidationException] if [name] is blank and
  /// [MissionNotFoundException] if there is no Mission Statement yet.
  Future<FocusArea> addFocusArea(String name, [String description = '']) async {
    final validName = _requireText(name, 'The name of a Focus Area');
    final statement = await _missions.findById(_ownerId);
    if (statement == null) {
      throw const MissionNotFoundException();
    }
    final record = FocusAreaRecord(
      id: _idGenerator(),
      ownerId: _ownerId,
      missionStatementId: statement.id,
      name: validName,
      description: description.trim(),
      updatedAt: _clock(),
      version: 0,
      deleted: false,
    );
    await _focusAreas.save(record);
    return _toFocusArea(record);
  }

  /// Throws [MissionValidationException] if [name] is blank and
  /// [FocusAreaNotFoundException] if there is no such Focus Area.
  Future<FocusArea> renameFocusArea(String id, String name) async {
    final validName = _requireText(name, 'The name of a Focus Area');
    final record = await _requireFocusArea(id);
    final renamed = record.copyWith(name: validName);
    await _focusAreas.save(renamed);
    return _toFocusArea(renamed);
  }

  /// Removes a Focus Area that no active task is linked to.
  ///
  /// Throws [FocusAreaNotFoundException] if there is no such Focus Area and
  /// [FocusAreaInUseException] if it still has active tasks (UC-1 4a).
  Future<void> removeFocusArea(String id) async {
    await _requireFocusArea(id);
    final linkedTasks = await _tasks.findAll(
      filter: TaskRecordFilter(focusAreaId: id, includeArchived: false),
    );
    final activeTaskCount = linkedTasks
        .where((task) => task.status != _completed)
        .length;
    if (activeTaskCount > 0) {
      throw FocusAreaInUseException(id, activeTaskCount);
    }
    await _focusAreas.delete(id);
  }

  Future<FocusAreaRecord?> _findFocusArea(String id) async {
    final record = await _focusAreas.findById(id);
    return record?.missionStatementId == _ownerId ? record : null;
  }

  Future<FocusAreaRecord> _requireFocusArea(String id) async =>
      await _findFocusArea(id) ?? (throw FocusAreaNotFoundException(id));

  /// Returns [value] without surrounding whitespace.
  static String _requireText(String value, String subject) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw MissionValidationException('$subject must not be empty.');
    }
    return trimmed;
  }

  static MissionStatement _toMissionStatement(
    MissionStatementRecord record,
    String currentText,
  ) => MissionStatement(
    id: record.id,
    currentVersion: record.currentVersion,
    lastUpdated: record.lastUpdated,
    currentText: currentText,
  );

  static FocusArea _toFocusArea(FocusAreaRecord record) => FocusArea(
    id: record.id,
    missionStatementId: record.missionStatementId,
    name: record.name,
    description: record.description,
  );
}
