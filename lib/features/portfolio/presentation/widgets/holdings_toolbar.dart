import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/choice_chip_row.dart';
import '../../domain/entities/holdings_view.dart';
import '../portfolio_labels.dart';
import '../providers/portfolio_providers.dart';

/// POR-05: category filter chips and the sort menu. Only reorders and hides
/// rows on the device; the totals card is never affected.
class HoldingsToolbar extends ConsumerWidget {
  const HoldingsToolbar({super.key});

  /// Key suffix for the "All" chip.
  static const _allKey = 'all';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(holdingsViewProvider);
    final categories = ref.watch(holdingCategoriesProvider);
    final controller = ref.read(holdingsViewProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A filter is pointless with a single category.
        if (categories.length > 1)
          ChoiceChipRow(
            semanticsLabel: AppStrings.filterByCategory,
            chips: [
              ChoiceChipData(
                key: AppKeys.categoryFilter(_allKey),
                label: AppStrings.filterAll,
                selected: view.category == null,
                onSelected: controller.clearFilter,
              ),
              for (final category in categories)
                ChoiceChipData(
                  key: AppKeys.categoryFilter(category.name),
                  label: category.label,
                  selected: view.category == category,
                  onSelected: () => controller.filterCategory(category),
                ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.sortedBy(view.sort.label),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionSecondary,
                ),
              ),
              PopupMenuButton<HoldingSort>(
                key: AppKeys.portfolioSortMenu,
                tooltip: AppStrings.sortBy,
                icon: const Icon(Icons.sort),
                initialValue: view.sort,
                onSelected: controller.sortBy,
                itemBuilder: (context) => [
                  for (final sort in HoldingSort.values)
                    CheckedPopupMenuItem(
                      key: AppKeys.holdingSort(sort.name),
                      value: sort,
                      checked: sort == view.sort,
                      child: Text(sort.label),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
