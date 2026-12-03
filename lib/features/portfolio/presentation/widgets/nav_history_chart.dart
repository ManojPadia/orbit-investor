import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../domain/entities/scheme_details.dart';

/// The scheme's NAV over time (from `navHistory`), with a touch tooltip.
class NavHistoryChart extends StatelessWidget {
  const NavHistoryChart({super.key, required this.points});

  /// Oldest first; at least two (the caller checks `canChartNav`).
  final List<NavPoint> points;

  /// Month labels on the time axis; four fit at 360 dp and 1.3x text.
  static const _timeLabelCount = 4;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].nav),
    ];
    final timeInterval = math
        .max(1, ((points.length - 1) / (_timeLabelCount - 1)).ceil())
        .toDouble();
    return Semantics(
      label: AppStrings.navHistoryChartSemantics,
      child: SizedBox(
        key: AppKeys.schemeNavChart,
        height: AppSizes.chartHeight,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (points.length - 1).toDouble(),
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  const FlLine(color: AppColors.divider, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  minIncluded: false,
                  maxIncluded: false,
                  reservedSize: AppSizes.chartLeftAxisReserved,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(
                      Fmt.navAxis(value),
                      style: AppTextStyles.chartAxis,
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: timeInterval,
                  reservedSize: AppSizes.chartBottomAxisReserved,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    if (index < 0 || index >= points.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                      child: Text(
                        Fmt.monthYear(points[index].date),
                        style: AppTextStyles.chartAxis,
                      ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.navy,
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItems: (spots) => [
                  for (final spot in spots)
                    LineTooltipItem(
                      '${Fmt.date(points[spot.spotIndex].date)}\n'
                      '${AppStrings.labelledValue(AppStrings.nav, Fmt.nav(spot.y))}',
                      AppTextStyles.chartTooltip,
                      textAlign: TextAlign.start,
                    ),
                ],
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                preventCurveOverShooting: true,
                color: AppColors.blue,
                barWidth: AppSizes.chartLineWidth,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.blue.withValues(alpha: AppOpacity.chartFill),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
