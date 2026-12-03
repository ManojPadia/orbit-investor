import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/entities/transaction.dart';

/// One transaction in a list. The same widget is used on Home and in
/// Transaction History (HOM-14), so both always look and behave alike.
///
/// Shows the scheme name (one line, ellipsis), type, date, amount exactly as
/// the API sent it, and a colour-coded status badge (HOM-12).
class TransactionRow extends StatelessWidget {
  TransactionRow({required this.transaction, required this.onTap})
    : super(key: AppKeys.transactionRow(transaction.transactionId));

  final TransactionSummary transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            _TypeIcon(transaction.type),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.schemeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStrong,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    AppStrings.dotSeparated(
                      transaction.type.label,
                      Fmt.date(transaction.date),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.captionSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Fmt.money(transaction.amount),
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusBadge(transaction.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeIcon extends StatelessWidget {
  const _TypeIcon(this.type);

  final TransactionType type;

  @override
  Widget build(BuildContext context) {
    final icon = switch (type) {
      TransactionType.purchase => Icons.add_circle_outline,
      TransactionType.sip => Icons.autorenew,
      TransactionType.redemption => Icons.remove_circle_outline,
      TransactionType.switchIn => Icons.login,
      TransactionType.switchOut => Icons.logout,
      TransactionType.unknown => Icons.receipt_long_outlined,
    };
    return Container(
      width: AppSizes.transactionIconCircle,
      height: AppSizes.transactionIconCircle,
      decoration: const BoxDecoration(
        color: AppColors.cardTint,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: AppSizes.iconMd, color: AppColors.navy),
    );
  }
}
