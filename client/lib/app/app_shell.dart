import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app_services.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/presentation/covey/covey.dart';
import 'package:sptm_client/presentation/dashboard/dashboard.dart';
import 'package:sptm_client/presentation/inbox/inbox.dart';
import 'package:sptm_client/presentation/mission/mission.dart';
import 'package:sptm_client/presentation/reports/reports.dart';
import 'package:sptm_client/presentation/tasks/tasks.dart';

enum _Destination {
  dashboard('Dashboard', Icons.dashboard_outlined),
  inbox('Inbox', Icons.inbox_outlined),
  taskList('Task List', Icons.checklist),
  coveyView('Covey View', Icons.grid_view),
  reports('Reports', Icons.bar_chart_outlined),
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
  /// From this width on, the navigation is a sidebar.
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

  Widget _buildView() {
    final AppServices(
      :missionManager,
      :taskManager,
      :prioritizationService,
      :gtdService,
      :progressService,
    ) = widget.services;
    return switch (_destination) {
      _Destination.dashboard => DashboardView(
        missionManager: missionManager,
        taskManager: taskManager,
        gtdService: gtdService,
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
        title: Text(
          isWide ? 'SPTM  |  ${_destination.label}' : _destination.label,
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
          FilledButton.icon(
            onPressed: _openTask,
            icon: const Icon(Icons.add),
            label: const Text('New Task'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: isWide
          ? Row(
              // Pages that are shorter than the window start at the top.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NavigationRail(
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
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              // Keeps the longest word in one piece on narrow phones.
              labelTextStyle: WidgetStatePropertyAll(
                Theme.of(context).textTheme.labelSmall
                    ?.copyWith(letterSpacing: 0),
              ),
              selectedIndex: _destination.index,
              onDestinationSelected: (index) =>
                  _goTo(_Destination.values[index]),
              destinations: [
                for (final destination in _Destination.values)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    label: _labelOf(destination),
                  ),
              ],
            ),
    );
  }
}
