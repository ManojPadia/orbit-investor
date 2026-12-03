import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../portfolio/domain/entities/portfolio_summary.dart';

/// HOM-03: area chart of current value over time with the invested amount as
/// a dashed second series, axis labels and a caption + legend underneath.
/// HOM-05: touch shows a tooltip with both values; when amounts are masked
/// the value axis and tooltips are hidden too.
class PerformanceChart extends StatelessWidget {
  const PerformanceChart({
    super.key,
    required this.performance,
    required this.masked,
  });

  final Performance performance;
  final bool masked;

  /// Invested is the baseline, so it is a quiet grey dashed line that
  /// contrasts clearly with the navy current-value area.
  static const _investedColor = AppColors.textSecondary;

  /// Month labels on the time axis; four fit at 360 dp and 1.3x text.
  static const _timeLabelCount = 4;

  @override
  Widget build(BuildContext context) {
    final points = performance.points;
    final current = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].currentValue),
    ];
    final invested = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].investedAmount),
    ];
    final timeInterval = math
        .max(1, ((points.length - 1) / (_timeLabelCount - 1)).ceil())
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: AppStrings.performanceChartSemantics,
          child: SizedBox(
            key: AppKeys.homePerformanceChart,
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
                      showTitles: !masked,
                      // The data's own min/max would be drawn on top of the
                      // nearest grid label; grid labels alone read cleanly.
                      minIncluded: false,
                      maxIncluded: false,
                      reservedSize: AppSizes.chartLeftAxisReserved,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          Fmt.compactRupees(value),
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
                  enabled: !masked,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.navy,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: double.infinity,
                    getTooltipItems: (spots) => [
                      for (final spot in spots) _tooltipFor(spot, points),
                    ],
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: current,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: AppColors.navy,
                    barWidth: AppSizes.chartLineWidth,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.navy.withValues(
                        alpha: AppOpacity.chartFill,
                      ),
                    ),
                  ),
                  LineChartBarData(
                    spots: invested,
                    color: _investedColor,
                    barWidth: AppSizes.chartLineWidth,
                    dashArray: const [
                      AppSizes.chartDashLength,
                      AppSizes.chartDashLength,
                    ],
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.performanceCaption(performance.period),
          style: AppTextStyles.captionSecondary,
        ),
        const SizedBox(height: AppSpacing.xs),
        const Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.xs,
          children: [
            ChartLegendKey(
              color: AppColors.navy,
              label: AppStrings.currentValue,
            ),
            ChartLegendKey(color: _investedColor, label: AppStrings.invested),
          ],
        ),
      ],
    );
  }

  /// Bar 0 is current value (its line also carries the date), bar 1 invested.
  static LineTooltipItem _tooltipFor(
    LineBarSpot spot,
    List<PerformancePoint> points,
  ) {
    final isCurrent = spot.barIndex == 0;
    final line = AppStrings.labelledValue(
      isCurrent ? AppStrings.currentValue : AppStrings.invested,
      Fmt.money(spot.y),
    );
    final text = isCurrent
        ? '${Fmt.date(points[spot.spotIndex].date)}\n$line'
        : line;
    return LineTooltipItem(
      text,
      AppTextStyles.chartTooltip,
      textAlign: TextAlign.start,
    );
  }
}

/// A coloured dot and a label, for chart legends.
class ChartLegendKey extends StatelessWidget {
  const ChartLegendKey({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.legendDot,
          height: AppSizes.legendDot,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(label, style: AppTextStyles.captionSecondary)),
      ],
    );
  }
}
