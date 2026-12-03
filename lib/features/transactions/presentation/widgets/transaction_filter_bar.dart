import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/choice_chip_row.dart';
import '../../domain/entities/transaction_filter.dart';
import '../providers/transaction_history_controller.dart';

/// TXN-05: one row of type chips and one of status chips. Each row scrolls
/// sideways, so it fits 360 dp at 1.3× text. Picking a chip reloads from
/// page 1 on the server.
class TransactionFilterBar extends ConsumerWidget {
  const TransactionFilterBar({super.key});

  /// Key suffix for the "All" chip of each row.
  static const _allKey = 'all';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final controller = ref.read(transactionHistoryProvider.notifier);
    return Material(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChoiceChipRow(
              semanticsLabel: AppStrings.filterByType,
              chips: [
                ChoiceChipData(
                  key: AppKeys.typeFilter(_allKey),
                  label: AppStrings.filterAll,
                  selected: filter.type == null,
                  onSelected: () => controller.setType(null),
                ),
                for (final type in TransactionFilter.typeOptions)
                  ChoiceChipData(
                    key: AppKeys.typeFilter(type.name),
                    label: type.label,
                    selected: filter.type == type,
                    onSelected: () => controller.setType(type),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ChoiceChipRow(
              semanticsLabel: AppStrings.filterByStatus,
              chips: [
                ChoiceChipData(
                  key: AppKeys.statusFilter(_allKey),
                  label: AppStrings.filterAll,
                  selected: filter.status == null,
                  onSelected: () => controller.setStatus(null),
                ),
                for (final status in TransactionFilter.statusOptions)
                  ChoiceChipData(
                    key: AppKeys.statusFilter(status.name),
                    label: status.label,
                    selected: filter.status == status,
                    onSelected: () => controller.setStatus(status),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
