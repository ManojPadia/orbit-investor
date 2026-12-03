import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/entities/sip.dart';

/// A compact SIP card for horizontal lists (HOM-09): scheme name, instalment
/// amount, frequency and next instalment date, plus a "Due soon" tag (HOM-11).
class SipCard extends StatelessWidget {
  SipCard({required this.sip, required this.dueSoon, required this.onTap})
    : super(key: AppKeys.sipCard(sip.sipId));

  final Sip sip;
  final bool dueSoon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.sipCardWidth,
      child: Material(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sip.schemeName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.dotSeparated(
                    Fmt.money(sip.amount),
                    sip.frequency.label,
                  ),
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.nextInstalmentOn(Fmt.date(sip.nextInstalmentDate)),
                  style: AppTextStyles.captionSecondary,
                ),
                if (dueSoon) ...[
                  const SizedBox(height: AppSpacing.md),
                  const TagPill(
                    text: AppStrings.dueSoon,
                    color: AppColors.pending,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
