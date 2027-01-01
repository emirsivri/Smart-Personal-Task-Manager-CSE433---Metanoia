import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/application/weekly_review/weekly_review.dart';
import 'package:sptm_client/presentation/weekly_review/review_schedule_dialog.dart';
import 'package:sptm_client/presentation/weekly_review/review_task_card.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _ReviewData = ({
  ReviewSchedule schedule,
  WeeklyReviewSession? session,
  List<InboxItem> inboxItems,
  List<Task> tasks,
  ProgressReport report,
  List<FocusArea> focusAreas,
  MissionStatement? statement,
});

/// Guides through the Weekly Review and edits its schedule (UC-7).
class WeeklyReviewView extends StatefulWidget {
  const WeeklyReviewView({
    super.key,
    required this.weeklyReviewService,
    required this.gtdService,
    required this.taskManager,
    required this.progressService,
    required this.missionManager,
    required this.onConvert,
    required this.onOpenTask,
    required this.onEditMission,
  });

  final WeeklyReviewService weeklyReviewService;
  final GTDService gtdService;
  final TaskManager taskManager;
  final ProgressService progressService;
  final MissionManager missionManager;

  /// Opens the form that converts the item to a Task.
  final ValueChanged<InboxItem> onConvert;
  final OpenTask onOpenTask;

  /// Completes when the user returns from editing the Mission Statement.
  final Future<void> Function() onEditMission;

  @override
  State<WeeklyReviewView> createState() => _WeeklyReviewViewState();
}

class _WeeklyReviewViewState
    extends LoadedState<WeeklyReviewView, _ReviewData> {
  /// The earlier step that the user went back to, if any.
  ReviewStep? _revisitedStep;
  var _isBusy = false;

  @override
  GTDService get observedGtd => widget.gtdService;

  @override
  ProgressService get observedProgress => widget.progressService;

  @override
  WeeklyReviewService get observedReview => widget.weeklyReviewService;

  @override
  Future<_ReviewData> load() async {
    final service = widget.weeklyReviewService;
    return (
      schedule: await service.getReviewSchedule(),
      inboxItems: await service.getUnprocessedInboxItems(),
      tasks: sortTasks(await service.getOverdueAndDeferredTasks()),
      report: await service.getWeeklyReport(),
      focusAreas: sortFocusAreas(await widget.missionManager.getFocusAreas()),
      statement: await service.getCurrentMissionStatement(),
      session: service.activeSession,
    );
  }

  /// Ignores further taps until [action] is done.
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _isBusy = true);
    await runAction(context, action);
    if (mounted) {
      setState(() => _isBusy = false);
    }
  }

  void _start() {
    _revisitedStep = null;
    _run(widget.weeklyReviewService.startReview);
  }

  void _next(WeeklyReviewSession session, ReviewStep step) {
    if (step == session.currentStep) {
      _run(() => widget.weeklyReviewService.completeStep(step));
      return;
    }
    final next = ReviewStep.values[step.index + 1];
    setState(() => _revisitedStep = next == session.currentStep ? null : next);
  }

  Future<void> _editSchedule(ReviewSchedule schedule) => showDialog<void>(
    context: context,
    builder: (_) => ReviewScheduleDialog(
      weeklyReviewService: widget.weeklyReviewService,
      schedule: schedule,
    ),
  );

  Future<void> _editMission() async {
    await widget.onEditMission();
    if (mounted) {
      // The message about the new version would cover the buttons below.
      ScaffoldMessenger.of(context).clearSnackBars();
      await reload();
    }
  }

  @override
  Widget buildLoaded(BuildContext context, _ReviewData data) {
    final session = data.session;
    final step = _revisitedStep ?? session?.currentStep;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            // Every step starts at its top.
            key: ValueKey(session == null ? null : step),
            padding: const EdgeInsets.all(24),
            child: _centered(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: session == null || step == null
                    ? [_buildSchedule(data.schedule), _buildWelcome(data)]
                    : [
                        _buildSchedule(data.schedule),
                        _buildProgress(step, session),
                        ..._buildStep(step, data),
                      ],
              ),
            ),
          ),
        ),
        if (session != null && step != null) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: _centered(_buildControls(session, step)),
          ),
        ],
      ],
    );
  }

  Widget _centered(Widget child) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );

  Widget _buildSchedule(ReviewSchedule schedule) => Wrap(
    spacing: 12,
    runSpacing: 4,
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        'Every ${schedule.day.label} at '
        '${formatTime(schedule.hour, schedule.minute)} · '
        'Reminder ${schedule.reminderEnabled ? 'On' : 'Off'}',
      ),
      TextButton.icon(
        onPressed: () => _editSchedule(schedule),
        icon: const Icon(Icons.edit_calendar_outlined),
        label: const Text('Edit schedule'),
      ),
    ],
  );

  Widget _buildWelcome(_ReviewData data) {
    final lastReviewAt = data.schedule.lastReviewAt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const SectionTitle('Look back and plan ahead'),
            const Text(
              'The Weekly Review takes you through your Inbox, your overdue '
              'and deferred tasks, your weekly progress and your Mission '
              'Statement.',
            ),
            Text(
              lastReviewAt == null
                  ? 'Not reviewed yet'
                  : 'Last review: ${formatDateTime(lastReviewAt)}',
            ),
            FilledButton(
              onPressed: _isBusy ? null : _start,
              child: const Text('Start Weekly Review'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(ReviewStep step, WeeklyReviewSession session) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Text('Step ${step.index + 1} of ${ReviewStep.values.length}'),
      LinearProgressIndicator(
        value: session.completedSteps.length / ReviewStep.values.length,
        semanticsLabel: 'Completed steps',
      ),
      const SizedBox(height: 4),
      SectionTitle(step.label),
    ],
  );

  List<Widget> _buildStep(ReviewStep step, _ReviewData data) => switch (step) {
    ReviewStep.emptyInbox => [
      if (data.inboxItems.isEmpty)
        const _Done('Inbox is empty')
      else
        const Text(
          'Decide for each item: does it require an action? If so, convert it '
          'to a task. Otherwise, delete it.',
        ),
      for (final item in data.inboxItems)
        InboxItemCard(
          key: ValueKey(item.id),
          item: item,
          gtdService: widget.gtdService,
          onConvert: widget.onConvert,
        ),
    ],
    ReviewStep.reviewOverdueAndDeferred => [
      if (data.tasks.isEmpty)
        const _Done('No overdue or deferred tasks')
      else
        const Text(
          'Decide for each task: give it a new date, continue with it, defer '
          'it or delete it.',
        ),
      for (final task in data.tasks)
        ReviewTaskCard(
          key: ValueKey(task.id),
          task: task,
          taskManager: widget.taskManager,
          onOpenTask: widget.onOpenTask,
        ),
    ],
    ReviewStep.reviewWeeklyReport => [
      Text(
        '${formatDay(data.report.periodStart)} – '
        '${formatDay(data.report.periodEnd)}',
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FigureCard(
            label: 'Time spent',
            value: formatDuration(data.report.totalTimeSpent),
          ),
          FigureCard(
            label: 'Completed tasks worked on',
            value: '${data.report.completedTasks}',
          ),
        ],
      ),
      const Text('Did every Focus Area get the time it deserves?'),
      FocusAreaTimeChart(report: data.report, focusAreas: data.focusAreas),
    ],
    ReviewStep.reviewMissionStatement => _buildMission(data.statement),
  };

  List<Widget> _buildMission(MissionStatement? statement) => [
    if (statement == null)
      const Text('You have not written a Mission Statement yet.')
    else ...[
      const Text(
        'Does it still say what matters to you? If so, there is nothing to '
        'change.',
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                statement.currentText,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontStyle: FontStyle.italic),
              ),
              Text(
                'Version ${statement.currentVersion} · '
                'updated ${formatDate(statement.lastUpdated)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    ],
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        onPressed: _editMission,
        icon: const Icon(Icons.edit_outlined),
        label: Text(
          statement == null
              ? 'Create Mission Statement'
              : 'Edit Mission Statement',
        ),
      ),
    ),
  ];

  Widget _buildControls(WeeklyReviewSession session, ReviewStep step) {
    final service = widget.weeklyReviewService;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      runSpacing: 8,
      children: [
        TextButton(
          onPressed: _isBusy ? null : () => _run(service.postponeReview),
          child: const Text('Postpone'),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (step != ReviewStep.values.first)
              OutlinedButton(
                onPressed: _isBusy
                    ? null
                    : () => setState(
                        () =>
                            _revisitedStep = ReviewStep.values[step.index - 1],
                      ),
                child: const Text('Back'),
              ),
            if (step == ReviewStep.values.last)
              FilledButton(
                onPressed: _isBusy ? null : () => _run(service.finishReview),
                child: const Text('Finish Review'),
              )
            else
              FilledButton(
                onPressed: _isBusy ? null : () => _next(session, step),
                child: const Text('Next Step'),
              ),
          ],
        ),
      ],
    );
  }
}

/// Tells that a step leaves nothing to do.
class _Done extends StatelessWidget {
  const _Done(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Icon(
        Icons.check_circle_outline,
        color: Theme.of(context).colorScheme.primary,
      ),
      Expanded(child: Text(text)),
    ],
  );
}
