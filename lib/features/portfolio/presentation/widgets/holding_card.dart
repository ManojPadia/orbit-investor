import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/entities/holding.dart';
import 'category_tag.dart';

/// POR-02: one scheme in one folio. Tapping it opens Scheme Details (POR-03).
class HoldingCard extends StatelessWidget {
  const HoldingCard({super.key, required this.holding, required this.onTap});

  final Holding holding;
  final VoidCallback onTap;

  /// Long scheme names wrap to two lines before they ellipsise.
  static const _nameMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    final h = holding;
    return Card(
      key: AppKeys.holdingCard(h.schemeCode, h.folioNumber),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: AppStrings.holdingSemantics(h.schemeName, h.folioNumber),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        h.schemeName,
                        maxLines: _nameMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    const Icon(Icons.chevron_right, color: AppColors.neutral),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    CategoryTag(
                      category: h.category,
                      subCategory: h.subCategory,
                    ),
                    if (h.hasActiveSip)
                      const TagPill(
                        text: AppStrings.sipActive,
                        color: AppColors.blue,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.labelledValue(AppStrings.folio, h.folioNumber),
                  style: AppTextStyles.captionSecondary,
                ),
                const Divider(height: AppSpacing.xxxl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledValue(
                        label: AppStrings.invested,
                        child: Text(
                          Fmt.money(h.investedAmount),
                          style: AppTextStyles.bodyStrong,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: LabeledValue(
                        label: AppStrings.currentValue,
                        child: Text(
                          Fmt.money(h.currentValue),
                          style: AppTextStyles.bodyStrong,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledValue(
                  label: AppStrings.returns,
                  child: ChangeText(
                    amount: h.returns,
                    percent: h.absoluteReturnPercent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
