import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/entities/sip.dart';

/// HOM-11: full SIP details in a bottom sheet.
class SipDetailsSheet extends StatelessWidget {
  const SipDetailsSheet({super.key, required this.sip});

  final Sip sip;

  static Future<void> show(BuildContext context, Sip sip) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        builder: (_) => SipDetailsSheet(sip: sip),
      );

  @override
  Widget build(BuildContext context) {
    final start = sip.startDate;
    final end = sip.endDate;
    return SafeArea(
      key: AppKeys.sipDetailsSheet,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          0,
          AppSpacing.xxl,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.sipDetailsTitle, style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(sip.schemeName, style: AppTextStyles.bodySecondary),
            const SizedBox(height: AppSpacing.lg),
            InfoRow(AppStrings.sipAmount, Fmt.money(sip.amount)),
            InfoRow(AppStrings.sipFrequency, sip.frequency.label),
            InfoRow(
              AppStrings.sipNextInstalment,
              Fmt.date(sip.nextInstalmentDate),
            ),
            if (start != null)
              InfoRow(AppStrings.sipStartDate, Fmt.date(start)),
            InfoRow(
              AppStrings.sipEndDate,
              end == null ? AppStrings.sipNoEndDate : Fmt.date(end),
            ),
            InfoRow(
              AppStrings.sipInstalmentsPaid,
              AppStrings.instalmentsProgress(
                sip.instalmentsPaid,
                sip.totalInstalments,
              ),
            ),
            if (sip.folioNumber.isNotEmpty)
              InfoRow(AppStrings.folio, sip.folioNumber),
            InfoRow(AppStrings.sipId, sip.sipId),
          ],
        ),
      ),
    );
  }
}
