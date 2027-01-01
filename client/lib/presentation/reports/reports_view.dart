import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/presentation/reports/focus_area_time_chart.dart';
import 'package:sptm_client/presentation/reports/time_trend_chart.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

typedef _ReportsData = ({
  ProgressReport report,
  ProgressSummary mission,
  List<(FocusArea, ProgressSummary)> focusAreas,
});

/// Shows the time spent in a period and the overall progress (UC-6).
class ReportsView extends StatefulWidget {
  const ReportsView({
    super.key,
    required this.missionManager,
    required this.progressService,
  });

  final MissionManager missionManager;
  final ProgressService progressService;

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends LoadedState<ReportsView, _ReportsData> {
  var _period = ReportPeriod.week;

  @override
  ProgressService get observedProgress => widget.progressService;

  @override
  Future<_ReportsData> load() async {
    final service = widget.progressService;
    return (
      report: await service.generateReport(_period),
      mission: await service.getMissionProgress(),
      focusAreas: [
        for (final area in sortFocusAreas(
          await widget.missionManager.getFocusAreas(),
        ))
          (area, await service.getFocusAreaProgress(area.id)),
      ],
    );
  }

  @override
  Widget buildLoaded(BuildContext context, _ReportsData data) {
    final report = data.report;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<ReportPeriod>(
                    segments: [
                      for (final period in ReportPeriod.values)
                        ButtonSegment(value: period, label: Text(period.label)),
                    ],
                    selected: {_period},
                    onSelectionChanged: (selection) {
                      setState(() => _period = selection.single);
                      reload();
                    },
                  ),
                  Text(
                    report.period == ReportPeriod.day
                        ? formatDay(report.periodEnd)
                        : '${formatDay(report.periodStart)} – '
                              '${formatDay(report.periodEnd)}',
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Figure(
                    label: 'Time spent',
                    value: formatDuration(report.totalTimeSpent),
                  ),
                  _Figure(
                    label: 'Completed tasks worked on',
                    value: '${report.completedTasks}',
                  ),
                ],
              ),
              _ChartCard(
                title: 'Time spent per Focus Area',
                child: _buildFocusAreaChart(data),
              ),
              if (report.period != ReportPeriod.day)
                _ChartCard(
                  title: 'Time spent per day',
                  child: report.totalTimeSpent == Duration.zero
                      ? const Text(
                          'No time logged in this period. Open a task to log '
                          'the time you spent on it.',
                        )
                      : TimeTrendChart(buckets: report.buckets),
                ),
              const SizedBox(height: 8),
              const SectionTitle('Progress until today'),
              _ProgressCard(title: 'Overall mission', summary: data.mission),
              for (final (area, summary) in data.focusAreas)
                _ProgressCard(title: area.name, summary: summary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFocusAreaChart(_ReportsData data) {
    final report = data.report;
    final removedTime = {...report.timePerFocusArea}
      ..removeWhere((id, _) => data.focusAreas.any((a) => a.$1.id == id));
    final rows = [
      for (final (area, _) in data.focusAreas)
        (
          label: area.name,
          timeSpent: report.timePerFocusArea[area.id] ?? Duration.zero,
        ),
      if (removedTime.isNotEmpty)
        (
          label: 'Removed Focus Areas',
          timeSpent: removedTime.values.reduce((a, b) => a + b),
        ),
      if (report.directMissionTime > Duration.zero)
        (label: 'Mission Statement', timeSpent: report.directMissionTime),
    ];
    return rows.isEmpty
        ? const Text('No Focus Areas yet. Add them under Mission Statement.')
        : FocusAreaTimeChart(rows: rows);
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(label, style: textTheme.bodySmall),
              Text(value, style: textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [SectionTitle(title), child],
      ),
    ),
  );
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.title, required this.summary});

  final String title;
  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percentage = formatPercentage(summary.completionRate);
    final tasks = summary.totalTasks == 0
        ? 'No tasks yet'
        : '${summary.completedTasks} of ${summary.totalTasks} tasks completed';
    final time = '${formatDuration(summary.totalTimeSpent)} spent';
    return Semantics(
      container: true,
      label: '$title: $percentage, $tasks, $time',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(title, style: textTheme.titleMedium)),
                  Text(percentage, style: textTheme.titleMedium),
                ],
              ),
              LinearProgressIndicator(value: summary.completionRate),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(tasks, style: textTheme.bodySmall),
                  if (summary.archivedTasks > 0)
                    Text(
                      '${summary.archivedTasks} of them archived',
                      style: textTheme.bodySmall,
                    ),
                  Text(time, style: textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
