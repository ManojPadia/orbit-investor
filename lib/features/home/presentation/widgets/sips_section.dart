import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/app_shell.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../../../core/presentation/widgets/state_views.dart';
import '../../../../core/providers.dart';
import '../../../sips/domain/entities/sip.dart';
import '../../../sips/presentation/widgets/sip_card.dart';
import '../../../sips/presentation/widgets/sip_details_sheet.dart';
import '../providers/home_providers.dart';

/// D · My SIPs (HOM-09..11).
class SipsSection extends ConsumerWidget {
  const SipsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sips = ref.watch(activeSipsProvider);
    // The header shows the API's count and monthly total once loaded.
    final loaded = sips.value?.data;
    final title = loaded == null || loaded.isEmpty
        ? AppStrings.sipsTitle
        : AppStrings.sipsHeader(
            loaded.activeCount,
            Fmt.money(loaded.totalMonthlyAmount),
          );
    return SectionCard(
      key: AppKeys.homeSipsSection,
      title: title,
      child: AsyncValueView(
        value: sips,
        compact: true,
        onRetry: () => ref.read(homeControllerProvider.notifier).reloadSips(),
        isEmpty: (fetched) => fetched.data.isEmpty,
        // HOM-10: empty state opens the Calculator tab in SIP mode.
        empty: Builder(
          builder: (context) => EmptyView(
            message: AppStrings.noActiveSips,
            icon: Icons.event_repeat,
            compact: true,
            actionLabel: AppStrings.openSipCalculator,
            actionKey: AppKeys.homeSipsEmptyAction,
            onAction: () {
              ref.read(homeControllerProvider.notifier).prepareSipCalculator();
              StatefulNavigationShell.of(context)
                  .goBranch(AppTab.calculator.index);
            },
          ),
        ),
        data: (fetched) => _SipCards(fetched.data.sips),
      ),
    );
  }
}

class _SipCards extends ConsumerWidget {
  const _SipCards(this.sips);

  final List<Sip> sips;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(clockProvider)();
    // A handful of SIPs at most, so a scrolling Row (equal-height cards via
    // IntrinsicHeight) is simpler than a horizontal ListView, which would
    // need a fixed height around wrapping text.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < sips.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.lg),
              SipCard(
                sip: sips[i],
                dueSoon: sips[i].isDueSoon(today),
                onTap: () => SipDetailsSheet.show(context, sips[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
