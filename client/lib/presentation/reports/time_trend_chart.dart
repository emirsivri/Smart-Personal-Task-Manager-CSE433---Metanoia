import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Shows the time spent on every day of a period. At least one day must have
/// some.
class TimeTrendChart extends StatelessWidget {
  const TimeTrendChart({super.key, required this.buckets});

  final List<ProgressBucket> buckets;

  static const _axisWidth = 64.0;

  /// Distances between the horizontal lines, in minutes.
  static const _intervals = [5, 15, 30, 60, 120, 240, 480, 720, 1440];

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: [
      for (final bucket in buckets)
        if (bucket.timeSpent > Duration.zero)
          '${formatDay(bucket.date)}: ${formatDuration(bucket.timeSpent)}',
    ].join(', '),
    excludeSemantics: true,
    child: SizedBox(
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            _buildChart(context, constraints.maxWidth - _axisWidth),
      ),
    ),
  );

  Widget _buildChart(BuildContext context, double plotWidth) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.bodySmall;
    final longest = buckets.map((b) => b.timeSpent.inMinutes).reduce(max);
    final interval = _intervals.firstWhere(
      (interval) => longest <= 4 * interval,
      orElse: () => (longest / 4 / 1440).ceil() * 1440,
    );
    final isWeek = buckets.length <= 7;
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        minY: 0,
        maxY: ((longest / interval).ceil() * interval).toDouble(),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: interval.toDouble(),
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.outlineVariant, strokeWidth: 1),
        ),
        borderData: FlBorderData(
          border: Border(bottom: BorderSide(color: colors.outline)),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: _axisWidth,
              interval: interval.toDouble(),
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  formatDuration(Duration(minutes: value.round())),
                  style: labelStyle,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                // In a month, only every seventh day has room for its date.
                final isLabelled =
                    isWeek || (buckets.length - 1 - index) % 7 == 3;
                return SideTitleWidget(
                  meta: meta,
                  child: isLabelled
                      ? Text(
                          DateFormat(isWeek ? 'E' : 'd MMM')
                              .format(buckets[index].date),
                          style: labelStyle,
                        )
                      : const SizedBox.shrink(),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) => colors.inverseSurface,
            getTooltipItem: (group, _, _, _) {
              final bucket = buckets[group.x];
              return BarTooltipItem(
                '${formatDay(bucket.date)}\n${formatDuration(bucket.timeSpent)}',
                TextStyle(color: colors.onInverseSurface),
              );
            },
          ),
        ),
        barGroups: [
          for (final (index, bucket) in buckets.indexed)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: bucket.timeSpent.inMinutes.toDouble(),
                  width: min(24, plotWidth / buckets.length * 0.7),
                  color: colors.primary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
