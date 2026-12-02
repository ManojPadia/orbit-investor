import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/constants/app_keys.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/placeholder_view.dart';

/// SCR-03 Transaction History, a sub-screen of the Home tab. Placeholder
/// until Phase 4; it exists now so per-tab stacks (NAV-02/03) are demonstrable.
class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  /// Opaque id used only to preview the details route until real data lands.
  static const _previewTransactionId = 'preview';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.transactionHistoryTitle)),
      body: PlaceholderView(
        message: AppStrings.transactionHistoryPlaceholder,
        actionLabel: AppStrings.openTransaction,
        actionKey: AppKeys.transactionsOpenDetails,
        onAction: () =>
            context.go(Routes.transactionDetails(_previewTransactionId)),
      ),
    );
  }
}
