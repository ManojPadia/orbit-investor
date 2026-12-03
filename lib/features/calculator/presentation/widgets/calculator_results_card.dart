import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/returns_calculator.dart';
import '../providers/calculator_controller.dart';

/// Invested / Est. Returns / Maturity (CAL-04) with an invested-vs-returns
/// doughnut (CAL-08). Hidden while any input is invalid (CAL-03).
class CalculatorResultsCard extends ConsumerWidget {
  const CalculatorResultsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(
      calculatorEvaluationProvider.select((e) => e.result),
    );
    return SectionCard(
      title: AppStrings.calculatorResultsTitle,
      child: result == null
          ? Text(
              AppStrings.calculatorResultsHidden,
              key: AppKeys.calculatorResultsHidden,
              style: AppTextStyles.bodySecondary,
            )
          : _Results(result, key: AppKeys.calculatorResults),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.result, {super.key});

  final CalculationResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: AppStrings.calculatorChartSemantics,
          child: SizedBox(
            key: AppKeys.calculatorChart,
            height: AppSizes.doughnutSize,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: AppSizes.doughnutHole,
                sectionsSpace: AppSpacing.xxs,
                sections: [
                  _section(result.invested, AppColors.invested),
                  _section(result.estimatedReturns, AppColors.returns),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _ResultRow(
          key: AppKeys.calculatorInvested,
          label: AppStrings.calculatorInvested,
          value: Fmt.rupees(result.invested),
          color: AppColors.invested,
        ),
        _ResultRow(
          key: AppKeys.calculatorReturns,
          label: AppStrings.calculatorReturns,
          value: Fmt.rupees(result.estimatedReturns),
          color: AppColors.returns,
        ),
        const Divider(),
        _ResultRow(
          key: AppKeys.calculatorMaturity,
          label: AppStrings.calculatorMaturity,
          value: Fmt.rupees(result.maturity),
          valueStyle: AppTextStyles.title,
        ),
      ],
    );
  }

  static PieChartSectionData _section(double value, Color color) =>
      PieChartSectionData(
        value: value,
        color: color,
        radius: AppSizes.doughnutRing,
        showTitle: false,
      );
}

/// Legend dot (when [color] is set), label, and the rupee value.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Color? color;
  final TextStyle? valueStyle;

  /// Same split as `InfoRow`: large maturity values get the wider share and
  /// wrap rather than overflow at 360 dp and 1.3× text.
  static const _labelFlex = 4;
  static const _valueFlex = 5;

  @override
  Widget build(BuildContext context) {
    final dot = color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          if (dot != null) ...[
            Container(
              width: AppSizes.legendDot,
              height: AppSizes.legendDot,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            flex: _labelFlex,
            child: Text(label, style: AppTextStyles.bodySecondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: _valueFlex,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: valueStyle ?? AppTextStyles.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}
