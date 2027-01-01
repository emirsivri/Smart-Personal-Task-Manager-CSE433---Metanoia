import 'package:sptm_client/application/prioritization/classification_suggestion.dart';
import 'package:sptm_client/application/prioritization/covey_classifier.dart';
import 'package:sptm_client/application/prioritization/default_covey_classifier.dart';
import 'package:sptm_client/application/prioritization/prioritization_exceptions.dart';
import 'package:sptm_client/application/task_management/task_management.dart';

/// Facade of `Prioritization`: assigns Tasks to the quadrants of the Covey
/// matrix (FR-3, UC-3).
///
/// Suggestions are never applied without the user's consent. Unknown tasks
/// cause a [TaskNotFoundException], and classifying archived ones a
/// [TaskStateException].
class PrioritizationService {
  PrioritizationService({
    required this._tasks,
    this._classifier = const DefaultCoveyClassifier(),
  });

  final TaskManager _tasks;
  final CoveyClassifier _classifier;

  /// Suggestions that the user has not responded to, by task id.
  final _pending = <String, ClassificationSuggestion>{};

  /// Proposes a quadrant without changing the task.
  Future<ClassificationSuggestion> suggestQuadrant(String taskId) async {
    final task = await _tasks.getTaskById(taskId);
    if (task == null) {
      throw TaskNotFoundException(taskId);
    }
    if (task.archived) {
      throw const TaskStateException('Archived tasks cannot be classified.');
    }
    return _pending[taskId] = _classifier.suggest(task);
  }

  /// Applies the latest suggestion exactly as it was made.
  ///
  /// Throws [NoPendingSuggestionException] if there is none.
  Future<Task> acceptSuggestion(String taskId) async {
    final suggestion = _pending[taskId];
    if (suggestion == null) {
      throw NoPendingSuggestionException(taskId);
    }
    return setQuadrant(taskId, suggestion.quadrant);
  }

  /// Stores the user's own choice, or unclassifies the task if [quadrant] is
  /// null. Any pending suggestion for the task is dropped.
  Future<Task> setQuadrant(String taskId, CoveyQuadrant? quadrant) async {
    final task = await _tasks.setQuadrant(taskId, quadrant);
    _pending.remove(taskId);
    return task;
  }

  /// Returns the classified tasks of every quadrant, without archived ones.
  Future<Map<CoveyQuadrant, List<Task>>> getQuadrantView({
    String? focusAreaId,
    String? contextId,
  }) async {
    final view = {
      for (final quadrant in CoveyQuadrant.values) quadrant: <Task>[],
    };
    final tasks = await _tasks.findTasks(
      TaskFilter(focusAreaId: focusAreaId, contextId: contextId),
    );
    for (final task in tasks) {
      view[task.quadrant]?.add(task);
    }
    return view;
  }
}
