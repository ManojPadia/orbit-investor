import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../../../core/presentation/widgets/state_views.dart';
import '../../../transactions/presentation/widgets/transaction_row.dart';
import '../providers/home_providers.dart';

/// E · Recent transactions: the latest five, via the shared row (HOM-12..14).
class RecentTransactionsSection extends ConsumerWidget {
  const RecentTransactionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentTransactionsProvider);
    return SectionCard(
      key: AppKeys.homeRecentSection,
      title: AppStrings.recentTransactionsTitle,
      // HOM-13: History and Details open inside the Home tab (child routes),
      // so the bottom bar stays visible.
      trailing: TextButton(
        key: AppKeys.homeViewTransactions,
        onPressed: () => context.go(Routes.transactions),
        child: const Text(AppStrings.viewAll),
      ),
      child: AsyncValueView(
        value: recent,
        compact: true,
        onRetry: () =>
            ref.read(homeControllerProvider.notifier).reloadTransactions(),
        isEmpty: (fetched) => fetched.data.isEmpty,
        empty: const EmptyView(
          message: AppStrings.noTransactions,
          icon: Icons.receipt_long_outlined,
          compact: true,
        ),
        data: (fetched) => Column(
          children: [
            for (var i = 0; i < fetched.data.length; i++) ...[
              if (i > 0) const Divider(),
              TransactionRow(
                transaction: fetched.data[i],
                // push, not go: Back from Details returns to Home rather
                // than to History, which the user never opened.
                onTap: () => context.push(
                  Routes.transactionDetails(fetched.data[i].transactionId),
                  extra: fetched.data[i],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
