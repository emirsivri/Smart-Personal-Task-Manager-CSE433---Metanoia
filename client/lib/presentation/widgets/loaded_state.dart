import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/presentation/widgets/dialogs.dart';
import 'package:sptm_client/presentation/widgets/refresh_scope.dart';

/// State of a widget that shows [D], which it gets from the facades.
///
/// While reloading, the previous data stays visible.
abstract class LoadedState<W extends StatefulWidget, D> extends State<W>
    implements
        TaskChangedListener,
        GtdChangedListener,
        ProgressChangedListener,
        WeeklyReviewChangedListener {
  D? _data;
  String? _error;
  var _latestRequest = 0;
  int? _revision;

  Future<D> load();

  Widget buildLoaded(BuildContext context, D data);

  /// The data is reloaded whenever a task of this manager changes.
  TaskManager? get observedTasks => null;

  /// The data is reloaded whenever this service announces a change.
  GTDService? get observedGtd => null;

  /// The data is reloaded whenever this service announces a change, which it
  /// also does for tasks.
  ProgressService? get observedProgress => null;

  /// The data is reloaded whenever this service announces a change.
  WeeklyReviewService? get observedReview => null;

  @override
  void initState() {
    super.initState();
    observedTasks?.subscribe(this);
    observedGtd?.subscribe(this);
    observedProgress?.subscribe(this);
    observedReview?.subscribe(this);
  }

  /// Also called once after [initState].
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final revision = RefreshScope.of(context);
    if (revision != _revision) {
      _revision = revision;
      unawaited(reload());
    }
  }

  @override
  void dispose() {
    observedTasks?.unsubscribe(this);
    observedGtd?.unsubscribe(this);
    observedProgress?.unsubscribe(this);
    observedReview?.unsubscribe(this);
    super.dispose();
  }

  @override
  void onTaskChanged(Task task) => unawaited(reload());

  @override
  void onGtdChanged() => unawaited(reload());

  @override
  void onProgressChanged() => unawaited(reload());

  @override
  void onWeeklyReviewChanged() => unawaited(reload());

  Future<void> reload() async {
    final request = ++_latestRequest;
    D? data;
    String? error;
    try {
      data = await load();
    } on Object catch (e, stackTrace) {
      error = describeError(e, stackTrace);
    }
    // A later request shows newer data.
    if (mounted && request == _latestRequest) {
      setState(() {
        _data = data;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(error, textAlign: TextAlign.center),
            FilledButton(onPressed: reload, child: const Text('Try again')),
          ],
        ),
      );
    }
    final data = _data;
    return data == null
        ? const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading'),
          )
        : buildLoaded(context, data);
  }
}
