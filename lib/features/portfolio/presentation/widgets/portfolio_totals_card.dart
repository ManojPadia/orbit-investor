import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/entities/holding.dart';

/// POR-01: current value, invested, returns (₹ and %), scheme and folio
/// counts, exactly as the API sent them.
class PortfolioTotalsCard extends StatelessWidget {
  const PortfolioTotalsCard({
    super.key,
    required this.totals,
    required this.asOnDate,
  });

  final PortfolioTotals totals;
  final DateTime asOnDate;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      key: AppKeys.portfolioTotals,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.asOn(Fmt.date(asOnDate)),
            style: AppTextStyles.captionSecondary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(AppStrings.currentValue, style: AppTextStyles.bodySecondary),
          // Keeps a large portfolio on one line at 360 dp / 1.3x text.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              Fmt.money(totals.currentValue),
              style: AppTextStyles.amountHero,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledValue(
                  label: AppStrings.invested,
                  child: Text(
                    Fmt.money(totals.investedAmount),
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: LabeledValue(
                  label: AppStrings.returns,
                  child: ChangeText(
                    amount: totals.returns,
                    percent: totals.absoluteReturnPercent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: LabeledValue(
                  label: AppStrings.schemes,
                  child: Text(
                    '${totals.schemeCount}',
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: LabeledValue(
                  label: AppStrings.folios,
                  child: Text(
                    '${totals.folioCount}',
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
