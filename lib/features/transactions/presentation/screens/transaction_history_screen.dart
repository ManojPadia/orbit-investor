import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../../../core/presentation/widgets/state_views.dart';
import '../../domain/entities/transaction.dart';
import '../providers/transaction_history_controller.dart';
import '../widgets/transaction_filter_bar.dart';
import '../widgets/transaction_row.dart';

/// SCR-03 Transaction History, on the Home tab's stack (TXN-01..05).
class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(transactionHistoryProvider);
    final controller = ref.read(transactionHistoryProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.transactionHistoryTitle)),
      body: Column(
        children: [
          const TransactionFilterBar(),
          const Divider(height: 1),
          Expanded(
            child: AsyncValueView(
              value: value,
              // TXN-03: a first-page failure is a full-screen error.
              onRetry: controller.retry,
              isEmpty: (state) => state.isEmpty,
              empty: const _EmptyHistory(),
              data: (state) => _HistoryList(state: state),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryList extends ConsumerWidget {
  const _HistoryList({required this.state});

  final TransactionHistoryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = state.items;
    final cachedAt = state.cachedAt;
    final leading = cachedAt == null ? 0 : 1;
    return RefreshIndicator(
      // TXN-04: pull-to-refresh resets the list to page 1.
      onRefresh: ref.read(transactionHistoryProvider.notifier).refresh,
      child: ListView.builder(
        key: AppKeys.transactionsList,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        itemCount: leading + items.length + 1,
        itemBuilder: (context, index) {
          if (cachedAt != null && index == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.sm,
              ),
              child: OfflineBanner(savedAt: cachedAt),
            );
          }
          final i = index - leading;
          if (i == items.length) return _ListFooter(state: state);
          return _HistoryRow(
            transaction: items[i],
            isLast: i == items.length - 1,
          );
        },
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.transaction, required this.isLast});

  final TransactionSummary transaction;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        children: [
          TransactionRow(
            transaction: transaction,
            // The row goes along so Details can show it while it loads
            // (TXD-01); Details still fetches the full record.
            onTap: () => context.push(
              Routes.transactionDetails(transaction.transactionId),
              extra: transaction,
            ),
          ),
          if (!isLast) const Divider(height: 1),
        ],
      ),
    );
  }
}

/// The last list item: a loader while the next page loads, an inline Retry
/// when it failed, or the end-of-list marker (TXN-02 / TXN-03).
class _ListFooter extends ConsumerWidget {
  const _ListFooter({required this.state});

  final TransactionHistoryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(transactionHistoryProvider.notifier);

    // ListView.builder only builds items within its cache extent of the
    // viewport, so this footer is built exactly when the user nears the end
    // of the list (or when page 1 is too short to fill the screen). The
    // controller ignores repeat calls while a page is in flight.
    if (state.canLoadMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) controller.loadMore();
      });
    }

    final error = state.pageError;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: KeyedSubtree(
          key: AppKeys.transactionsPageRetry,
          child: ErrorView(
            message: userMessageFor(error),
            onRetry: controller.retryLoadMore,
            compact: true,
          ),
        ),
      );
    }
    if (state.reachedEnd) {
      return Padding(
        key: AppKeys.transactionsEndOfList,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Text(
          AppStrings.endOfList,
          textAlign: TextAlign.center,
          style: AppTextStyles.captionSecondary,
        ),
      );
    }
    return Padding(
      key: AppKeys.transactionsLoadingMore,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Semantics(
          label: AppStrings.loadingMoreTransactions,
          child: const SizedBox.square(
            dimension: AppSizes.inlineSpinner,
            child: CircularProgressIndicator(
              strokeWidth: AppSizes.inlineSpinnerStroke,
            ),
          ),
        ),
      ),
    );
  }
}

/// TXN-04 empty state. With a filter on, it offers to clear it instead.
class _EmptyHistory extends ConsumerWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(
      transactionFilterProvider.select((f) => f.isActive),
    );
    final controller = ref.read(transactionHistoryProvider.notifier);
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyView(
            icon: Icons.receipt_long_outlined,
            message: filtered
                ? AppStrings.noFilteredTransactions
                : AppStrings.noTransactions,
            actionLabel: filtered ? AppStrings.clearFilters : null,
            actionKey: AppKeys.transactionsClearFilters,
            onAction: filtered ? controller.clearFilters : null,
          ),
        ],
      ),
    );
  }
}
