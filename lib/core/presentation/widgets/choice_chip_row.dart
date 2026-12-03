import 'package:flutter/material.dart';

import '../../constants/app_dimens.dart';
import '../theme/app_theme.dart';

/// One chip of a [ChoiceChipRow].
class ChoiceChipData {
  const ChoiceChipData({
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

/// A single-choice row of chips that scrolls sideways, so it fits 360 dp at
/// 1.3× text. Used by the transaction filters (TXN-05) and the holdings
/// category filter (POR-05).
class ChoiceChipRow extends StatelessWidget {
  const ChoiceChipRow({
    super.key,
    required this.semanticsLabel,
    required this.chips,
  });

  final String semanticsLabel;
  final List<ChoiceChipData> chips;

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
