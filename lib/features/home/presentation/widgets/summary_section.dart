import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/app_shell.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../portfolio/domain/portfolio_summary.dart';
import '../../application/home_providers.dart';
import 'performance_chart.dart';

/// A · Portfolio summary card (HOM-01..05).
class SummarySection extends ConsumerWidget {
  const SummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final masked = ref.watch(amountsHiddenProvider);
    return SectionCard(
      key: AppKeys.homeSummarySection,
      title: AppStrings.portfolioSummaryTitle,
      trailing: IconButton(
        key: AppKeys.homePrivacyToggle,
        tooltip: masked ? AppStrings.showAmounts : AppStrings.hideAmounts,
        icon: Icon(
          masked ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
        onPressed: () => ref.read(amountsHiddenProvider.notifier).toggle(),
      ),
      child: AsyncValueView(
        value: summary,
        compact: true,
        onRetry: () =>
            ref.read(homeControllerProvider.notifier).reloadSummary(),
        loading: const SkeletonBlock(height: AppSizes.chartHeight),
        data: (fetched) => _SummaryBody(summary: fetched.data, masked: masked),
      ),
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({required this.summary, required this.masked});

  final PortfolioSummary summary;
  final bool masked;

  String _amount(double value) =>
      masked ? AppStrings.maskedAmount : Fmt.money(value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.asOn(Fmt.date(summary.asOnDate)),
          style: AppTextStyles.captionSecondary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(AppStrings.currentValue, style: AppTextStyles.bodySecondary),
        // HOM-01: the current value is the most prominent figure. FittedBox
        // keeps a large portfolio on one line at 360 dp / 1.3x text.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            _amount(summary.currentValue),
            style: AppTextStyles.amountHero,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Figure(
                label: AppStrings.invested,
                child: Text(
                  _amount(summary.investedAmount),
                  style: AppTextStyles.bodyStrong,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: _Figure(
                label: AppStrings.returns,
                // HOM-02: signed, green when >= 0, red when negative.
                child: masked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.maskedAmount,
                            style: AppTextStyles.bodyStrong,
                          ),
                          ChangeText(percent: summary.absoluteReturnPercent),
                        ],
                      )
                    : ChangeText(
                        amount: summary.returns,
                        percent: summary.absoluteReturnPercent,
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (summary.performance.canChart)
          PerformanceChart(performance: summary.performance, masked: masked)
        else
          Text(
            AppStrings.performanceUnavailable,
            style: AppTextStyles.captionSecondary,
          ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            key: AppKeys.homeViewPortfolio,
            // HOM-04: switch to the Portfolio tab, keeping its own stack.
            onPressed: () =>
                StatefulNavigationShell.of(context)
                    .goBranch(AppTab.portfolio.index),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.chevron_right),
            label: const Text(AppStrings.viewPortfolio),
          ),
        ),
      ],
    );
  }
}

/// A small label above a value.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.captionSecondary),
        const SizedBox(height: AppSpacing.xxs),
        child,
      ],
    );
  }
}
