import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/api_enums.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../portfolio/domain/portfolio_summary.dart';
import '../../application/home_providers.dart';

/// C · Asset allocation doughnut + legend (HOM-07 / HOM-08). Comes from the
/// same response as the summary card, so it shares its loading/error state.
class AllocationSection extends ConsumerWidget {
  const AllocationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    return SectionCard(
      key: AppKeys.homeAllocationSection,
      title: AppStrings.assetAllocationTitle,
      child: AsyncValueView(
        value: summary,
        compact: true,
        onRetry: () =>
            ref.read(homeControllerProvider.notifier).reloadSummary(),
        // HOM-08: never draw an empty chart.
        isEmpty: (fetched) => fetched.data.allocation.isEmpty,
        empty: const EmptyView(
          message: AppStrings.allocationEmpty,
          icon: Icons.donut_large_outlined,
          compact: true,
        ),
        data: (fetched) => _AllocationBody(fetched.data.allocation),
      ),
    );
  }
}

/// A distinct colour per known category; anything unrecognised is neutral
/// grey and keeps the API's label (HOM-07).
Color _colorFor(AssetCategory category) => switch (category) {
  AssetCategory.equity => AppColors.equity,
  AssetCategory.debt => AppColors.debt,
  AssetCategory.hybrid => AppColors.hybrid,
  AssetCategory.unknown => AppColors.neutral,
};

class _AllocationBody extends StatelessWidget {
  const _AllocationBody(this.slices);

  final List<AllocationSlice> slices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: AppStrings.allocationChartSemantics,
          child: SizedBox(
            key: AppKeys.homeAllocationChart,
            height: AppSizes.doughnutSize,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: AppSizes.doughnutHole,
                sectionsSpace: AppSpacing.xxs,
                sections: [
                  for (final s in slices)
                    PieChartSectionData(
                      value: s.percentage,
                      color: _colorFor(s.category),
                      radius: AppSizes.doughnutRing,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final s in slices) _LegendRow(s),
      ],
    );
  }
}

/// Category label and current value on the left, percentage on the right.
class _LegendRow extends StatelessWidget {
  const _LegendRow(this.slice);

  final AllocationSlice slice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: AppSizes.legendDot,
            height: AppSizes.legendDot,
            decoration: BoxDecoration(
              color: _colorFor(slice.category),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slice.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body,
                ),
                Text(
                  Fmt.money(slice.currentValue),
                  style: AppTextStyles.captionSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(Fmt.percent(slice.percentage), style: AppTextStyles.bodyStrong),
        ],
      ),
    );
  }
}
