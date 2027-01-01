import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/presentation/widgets/labels.dart';

/// Compares the time spent on Focus Areas with horizontal bars, whose names and
/// values are written next to them.
class FocusAreaTimeChart extends StatelessWidget {
  const FocusAreaTimeChart({
    super.key,
    required this.report,
    required this.focusAreas,
  });

  final ProgressReport report;

  /// The current ones, in display order. They are shown even without any time.
  final List<FocusArea> focusAreas;

  static const _rowHeight = 40.0;

  List<({String label, Duration timeSpent})> _buildRows() {
    final removedTime = {...report.timePerFocusArea}
      ..removeWhere((id, _) => focusAreas.any((area) => area.id == id));
    return [
      for (final area in focusAreas)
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
  }

  @override
  Widget build(BuildContext context) {
    final rows = _buildRows();
    if (rows.isEmpty) {
      return const Text(
        'No Focus Areas yet. Add them under Mission Statement.',
      );
    }
    final colors = Theme.of(context).colorScheme;
    final longest = rows.map((row) => row.timeSpent.inMinutes).reduce(max);
    return Semantics(
      container: true,
      label: [
        for (final row in rows)
          '${row.label}: ${formatDuration(row.timeSpent)}',
      ].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        height: _rowHeight * rows.length,
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              flex: 2,
              child: _buildTexts([for (final row in rows) row.label]),
            ),
            Expanded(
              flex: 3,
              child: BarChart(
                BarChartData(
                  rotationQuarterTurns: 1,
                  alignment: BarChartAlignment.spaceAround,
                  minY: 0,
                  // Without any time, there still has to be a scale.
                  maxY: max(longest, 1).toDouble(),
                  titlesData: const FlTitlesData(show: false),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(
                    border: Border(
                      bottom: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                  barTouchData: const BarTouchData(enabled: false),
                  barGroups: [
                    for (final (index, row) in rows.indexed)
                      BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: row.timeSpent.inMinutes.toDouble(),
                            width: 16,
                            color: colors.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 88,
              child: _buildTexts([
                for (final row in rows) formatDuration(row.timeSpent),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  /// One text next to each bar.
  Widget _buildTexts(List<String> texts) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final text in texts)
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ),
    ],
  );
}
