import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/entities/transaction_details.dart';

/// TXD-06: `statusHistory` as a vertical timeline, oldest first. The latest
/// step takes the transaction's status colour (green, amber or red).
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.events, required this.status});

  final List<StatusEvent> events;
  final TransactionStatus status;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: AppKeys.transactionStatusTimeline,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < events.length; i++)
          _TimelineStep(
            event: events[i],
            color: i == events.length - 1
                ? statusColor(status)
                : AppColors.navy,
            isLast: i == events.length - 1,
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.event,
    required this.color,
    required this.isLast,
  });

  final StatusEvent event;
  final Color color;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight lets the connector line stretch to the text's height,
    // which grows with the text scale. The list is a handful of steps.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.timelineDot,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xs),
                Container(
                  width: AppSizes.timelineDot,
                  height: AppSizes.timelineDot,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: AppSizes.timelineLineWidth,
                      color: AppColors.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.label, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    Fmt.dateTime(event.timestamp),
                    style: AppTextStyles.captionSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
