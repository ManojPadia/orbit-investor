import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/transaction_history_controller.dart';
import '../../domain/transaction_filter.dart';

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
            _ChipRow(
              semanticsLabel: AppStrings.filterByType,
              chips: [
                _FilterChipData(
                  key: AppKeys.typeFilter(_allKey),
                  label: AppStrings.filterAll,
                  selected: filter.type == null,
                  onSelected: () => controller.setType(null),
                ),
                for (final type in TransactionFilter.typeOptions)
                  _FilterChipData(
                    key: AppKeys.typeFilter(type.name),
                    label: type.label,
                    selected: filter.type == type,
                    onSelected: () => controller.setType(type),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _ChipRow(
              semanticsLabel: AppStrings.filterByStatus,
              chips: [
                _FilterChipData(
                  key: AppKeys.statusFilter(_allKey),
                  label: AppStrings.filterAll,
                  selected: filter.status == null,
                  onSelected: () => controller.setStatus(null),
                ),
                for (final status in TransactionFilter.statusOptions)
                  _FilterChipData(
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

class _FilterChipData {
  const _FilterChipData({
    required this.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Key key;
  final String label;
  final bool selected;
  final VoidCallback onSelected;
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.semanticsLabel, required this.chips});

  final String semanticsLabel;
  final List<_FilterChipData> chips;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Row(
          children: [
            for (final chip in chips)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: ChoiceChip(
                  key: chip.key,
                  label: Text(chip.label),
                  // Per chip, not in the theme: a state-resolved theme label
                  // style is not applied to unselected M3 chips.
                  labelStyle: chip.selected
                      ? AppTextStyles.chipSelected
                      : AppTextStyles.chip,
                  selected: chip.selected,
                  showCheckmark: false,
                  // Tapping the selected chip again keeps it selected: "All"
                  // is how a filter is cleared.
                  onSelected: (_) => chip.selected ? null : chip.onSelected(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
