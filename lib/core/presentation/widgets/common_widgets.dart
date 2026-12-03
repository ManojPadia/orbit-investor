import 'package:flutter/material.dart';

import '../../constants/app_dimens.dart';
import '../../constants/app_strings.dart';
import '../../domain/enums.dart';
import '../enum_labels.dart';
import '../format/formatters.dart';
import '../theme/app_theme.dart';

/// A small rounded label in [color] on a light tint of it: status badges,
/// "Due soon" tags.
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: AppOpacity.tint),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.badge.copyWith(color: color),
      ),
    );
  }
}

/// Colour-coded transaction status pill (SUCCESSFUL / PENDING / FAILED).
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final TransactionStatus status;

  @override
  Widget build(BuildContext context) =>
      TagPill(text: status.label, color: statusColor(status));
}

/// The colour that stands for a transaction status everywhere: badges, the
/// status timeline.
Color statusColor(TransactionStatus status) => switch (status) {
      TransactionStatus.success => AppColors.gain,
      TransactionStatus.pending => AppColors.pending,
      TransactionStatus.failed => AppColors.loss,
      TransactionStatus.unknown => AppColors.neutral,
    };

/// A signed amount and/or percentage, green when >= 0 and red when negative.
class ChangeText extends StatelessWidget {
  const ChangeText({
    super.key,
    this.amount,
    this.percent,
    this.style,
    this.color,
  });

  final double? amount;
  final double? percent;
  final TextStyle? style;

  /// Overrides the gain/loss colour (e.g. on a dark card).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final sign = amount ?? percent ?? 0;
    final parts = [
      if (amount != null) Fmt.signedMoney(amount!),
      if (percent != null)
        amount != null ? '(${Fmt.signedPercent(percent!)})' : Fmt.signedPercent(percent!),
    ];
    return Text(
      parts.join(' '),
      style: (style ?? AppTextStyles.bodyStrong).copyWith(
        color: color ?? AppColors.forChange(sign),
        fontWeight: AppTextStyles.bodyStrong.fontWeight,
      ),
    );
  }
}

/// A white card with an optional title row, used for dashboard sections.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: AppTextStyles.title,
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// A small label above a value: the figures on summary and holding cards.
class LabeledValue extends StatelessWidget {
  const LabeledValue({super.key, required this.label, required this.child});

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

/// A label/value row for details screens. Long values wrap; never clip.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.valueStyle});

  final String label;
  final String value;
  final TextStyle? valueStyle;

  /// Label takes 4/9 of the row, value 5/9: values are usually the longer.
  static const _labelFlex = 4;
  static const _valueFlex = 5;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: _labelFlex,
            child: Text(
              label,
              style: AppTextStyles.bodySecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: _valueFlex,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: valueStyle ?? AppTextStyles.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown above content that came from the offline cache.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.savedAt});

  final DateTime savedAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.pending.withValues(alpha: AppOpacity.tint),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: AppSizes.iconSm, color: AppColors.pending),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              AppStrings.offlineSavedAt(Fmt.dateTime(savedAt)),
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}
