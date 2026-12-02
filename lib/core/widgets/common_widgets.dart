import 'package:flutter/material.dart';

import '../enums/api_enums.dart';
import '../format/formatters.dart';
import '../theme/app_theme.dart';

/// Colour-coded transaction status pill (SUCCESSFUL / PENDING / FAILED).
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final TransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TransactionStatus.success => AppColors.gain,
      TransactionStatus.pending => AppColors.pending,
      TransactionStatus.failed => AppColors.loss,
      TransactionStatus.unknown => AppColors.neutral,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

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
      style: (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
        color: color ?? AppColors.forChange(sign),
        fontWeight: FontWeight.w600,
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
    this.padding = const EdgeInsets.all(16),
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// A label/value row for details screens. Long values wrap; never clip.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.valueStyle});

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: valueStyle ??
                  text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.pending.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18, color: AppColors.pending),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Offline · showing saved data from ${Fmt.dateTime(savedAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
