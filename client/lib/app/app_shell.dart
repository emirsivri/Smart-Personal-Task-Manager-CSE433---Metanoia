import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app_services.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/presentation/auth/auth.dart';
import 'package:sptm_client/presentation/covey/covey.dart';
import 'package:sptm_client/presentation/dashboard/dashboard.dart';
import 'package:sptm_client/presentation/inbox/inbox.dart';
import 'package:sptm_client/presentation/mission/mission.dart';
import 'package:sptm_client/presentation/reports/reports.dart';
import 'package:sptm_client/presentation/tasks/tasks.dart';
import 'package:sptm_client/presentation/weekly_review/weekly_review.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

enum _Destination {
  dashboard('Dashboard', Icons.dashboard_outlined),
  inbox('Inbox', Icons.inbox_outlined),
  taskList('Task List', Icons.checklist),
  coveyView('Covey View', Icons.grid_view),
  reports('Reports', Icons.bar_chart_outlined),
  weeklyReview('Weekly Review', Icons.event_repeat_outlined),
  missionStatement('Mission Statement', Icons.flag_outlined);

  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The navigation between the views.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.services});

  final AppServices services;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> implements GtdChangedListener {
  /// From this width on, the navigation is a sidebar instead of a drawer.
  static const _wideWidth = 840.0;

  /// From this width on, the sidebar shows its labels next to the icons.
  static const _extendedWidth = 1100.0;

  var _destination = _Destination.dashboard;

  /// The Focus Area that the Task List initially shows.
  String? _focusAreaId;

  /// The number of unprocessed InboxItems.
  var _inboxCount = 0;
  var _latestCount = 0;

  @override
  void initState() {
    super.initState();
    widget.services.gtdService.subscribe(this);
  }

  /// Also called once after [initState].
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    RefreshScope.of(context);
    unawaited(_countInbox());
  }

  @override
  void dispose() {
    widget.services.gtdService.unsubscribe(this);
    super.dispose();
  }

  @override
  void onGtdChanged() => unawaited(_countInbox());

  Future<void> _countInbox() async {
    final request = ++_latestCount;
    final items = await widget.services.gtdService.getUnprocessedItems();
    // A later request knows the newer count.
    if (mounted && request == _latestCount) {
      setState(() => _inboxCount = items.length);
    }
  }

  String _labelOf(_Destination destination) =>
      destination == _Destination.inbox && _inboxCount > 0
      ? '${destination.label} ($_inboxCount)'
      : destination.label;

  void _goTo(_Destination destination, {String? focusAreaId}) => setState(() {
    _destination = destination;
    _focusAreaId = focusAreaId;
  });

  Future<void> _capture() => showDialog<void>(
    context: context,
    builder: (_) => CaptureDialog(gtdService: widget.services.gtdService),
  );

  Future<void> _openTask([String? taskId]) => _openForm(taskId: taskId);

  Future<void> _openForm({String? taskId, InboxItem? inboxItem}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (formContext) => TaskFormView(
            missionManager: widget.services.missionManager,
            taskManager: widget.services.taskManager,
            prioritizationService: widget.services.prioritizationService,
            gtdService: widget.services.gtdService,
            progressService: widget.services.progressService,
            taskId: taskId,
            inboxItem: inboxItem,
            onOpenMission: () {
              Navigator.of(formContext).pop();
              _goTo(_Destination.missionStatement);
            },
          ),
        ),
      );

  /// Keeps the current view, so that a Weekly Review can go on afterwards.
  Future<void> _editMission() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(_Destination.missionStatement.label)),
        body: SafeArea(
          child: MissionStatementView(
            missionManager: widget.services.missionManager,
          ),
        ),
      ),
    ),
  );

  Future<void> _startReview() async {
    final isStarted = await runAction(
      context,
      widget.services.weeklyReviewService.startReview,
    );
    if (isStarted && mounted) {
      _goTo(_Destination.weeklyReview);
    }
  }

  Widget _buildView() {
    final AppServices(
      :missionManager,
      :taskManager,
      :prioritizationService,
      :gtdService,
      :progressService,
      :weeklyReviewService,
      :authService,
    ) = widget.services;
    return switch (_destination) {
      _Destination.dashboard => DashboardView(
        missionManager: missionManager,
        taskManager: taskManager,
        gtdService: gtdService,
        weeklyReviewService: weeklyReviewService,
        authService: authService,
        onStartReview: _startReview,
        onOpenTask: _openTask,
        onOpenMission: () => _goTo(_Destination.missionStatement),
        onOpenCoveyView: () => _goTo(_Destination.coveyView),
        onOpenFocusArea: (id) => _goTo(_Destination.taskList, focusAreaId: id),
      ),
      _Destination.inbox => InboxView(
        gtdService: gtdService,
        onConvert: (item) => _openForm(inboxItem: item),
      ),
      _Destination.taskList => TaskListView(
        missionManager: missionManager,
        taskManager: taskManager,
        prioritizationService: prioritizationService,
        gtdService: gtdService,
        initialFocusAreaId: _focusAreaId,
        onOpenTask: _openTask,
        onOpenMission: () => _goTo(_Destination.missionStatement),
      ),
      _Destination.coveyView => CoveyQuadrantView(
        missionManager: missionManager,
        taskManager: taskManager,
        prioritizationService: prioritizationService,
        gtdService: gtdService,
        progressService: progressService,
        onOpenTask: _openTask,
        onOpenTaskList: () => _goTo(_Destination.taskList),
      ),
      _Destination.reports => ReportsView(
        missionManager: missionManager,
        progressService: progressService,
      ),
      _Destination.weeklyReview => WeeklyReviewView(
        weeklyReviewService: weeklyReviewService,
        gtdService: gtdService,
        taskManager: taskManager,
        progressService: progressService,
        missionManager: missionManager,
        onConvert: (item) => _openForm(inboxItem: item),
        onOpenTask: _openTask,
        onEditMission: _editMission,
      ),
      _Destination.missionStatement => MissionStatementView(
        missionManager: missionManager,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= _wideWidth;
    final view = SafeArea(child: _buildView());
    return Scaffold(
      appBar: AppBar(
        title: isWide
            ? Text('SPTM  |  ${_destination.label}')
            // Shrinks long titles on narrow phones instead of cutting them off.
            : FittedBox(fit: BoxFit.scaleDown, child: Text(_destination.label)),
        titleSpacing: isWide ? null : 0,
        leading: isWide
            ? null
            : Builder(
                builder: (context) => IconButton(
                  onPressed: Scaffold.of(context).openDrawer,
                  tooltip: 'Open navigation menu',
                  icon: Badge(
                    isLabelVisible: _inboxCount > 0,
                    label: Text(
                      '$_inboxCount',
                      semanticsLabel: '$_inboxCount unprocessed Inbox items',
                    ),
                    child: const Icon(Icons.menu),
                  ),
                ),
              ),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        actions: [
          if (isWide)
            OutlinedButton.icon(
              onPressed: _capture,
              icon: const Icon(Icons.add),
              label: const Text('Capture'),
            )
          else
            IconButton.outlined(
              onPressed: _capture,
              tooltip: 'Capture',
              icon: const Icon(Icons.move_to_inbox),
            ),
          const SizedBox(width: 8),
          if (isWide)
            FilledButton.icon(
              onPressed: _openTask,
              icon: const Icon(Icons.add),
              label: const Text('New Task'),
            )
          else
            IconButton.filled(
              onPressed: _openTask,
              tooltip: 'New Task',
              icon: const Icon(Icons.add),
            ),
          AccountMenu(authService: widget.services.authService),
          SizedBox(width: isWide ? 8 : 0),
        ],
      ),
      drawer: isWide
          ? null
          : NavigationDrawer(
              selectedIndex: _destination.index,
              onDestinationSelected: (index) {
                Navigator.of(context).pop();
                _goTo(_Destination.values[index]);
              },
              children: [
                const SizedBox(height: 12),
                for (final destination in _Destination.values)
                  NavigationDrawerDestination(
                    icon: Icon(destination.icon),
                    // Large system fonts shrink instead of overflowing.
                    label: Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(_labelOf(destination)),
                      ),
                    ),
                  ),
              ],
            ),
      body: isWide
          ? Row(
              // Pages that are shorter than the window start at the top.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NavigationRail(
                  scrollable: true,
                  extended: width >= _extendedWidth,
                  labelType: width >= _extendedWidth
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerLow,
                  selectedIndex: _destination.index,
                  onDestinationSelected: (index) =>
                      _goTo(_Destination.values[index]),
                  destinations: [
                    for (final destination in _Destination.values)
                      NavigationRailDestination(
                        icon: Icon(destination.icon),
                        label: Text(_labelOf(destination)),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: view),
              ],
            )
          : view,
    );
  }
}
