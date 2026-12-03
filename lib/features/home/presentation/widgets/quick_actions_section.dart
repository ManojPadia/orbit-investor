import 'package:flutter/material.dart';

import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import 'quick_action_tile.dart';

/// The four Home quick actions, in display order (HOM-06).
enum QuickAction {
  invest(AppStrings.actionInvest, Icons.trending_up),
  redeem(AppStrings.actionRedeem, Icons.account_balance_wallet_outlined),
  startSip(AppStrings.actionStartSip, Icons.event_repeat),
  statements(AppStrings.actionStatements, Icons.description_outlined);

  const QuickAction(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// B · Quick actions. Transaction flows are out of scope, so every tile shows
/// a "Coming soon" snackbar. Static UI: no data, so no loading/error states.
class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  void _comingSoon(BuildContext context, QuickAction action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppStrings.comingSoon(action.label))),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      key: AppKeys.homeQuickActions,
      title: AppStrings.quickActionsTitle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final action in QuickAction.values)
            Expanded(
              child: QuickActionTile(
                key: AppKeys.quickAction(action.name),
                icon: action.icon,
                label: action.label,
                onTap: () => _comingSoon(context, action),
              ),
            ),
        ],
      ),
    );
  }
}
