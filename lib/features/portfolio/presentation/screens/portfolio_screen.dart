import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/fetched.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../../../core/presentation/widgets/state_views.dart';
import '../../domain/entities/holding.dart';
import '../providers/portfolio_providers.dart';
import '../widgets/holding_card.dart';
import '../widgets/holdings_toolbar.dart';
import '../widgets/portfolio_totals_card.dart';

/// SCR-05 Portfolio tab root (POR-01..05).
class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdings = ref.watch(holdingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.portfolioTitle)),
      // POR-04: loading, error + Retry, empty and data.
      body: AsyncValueView(
        value: holdings,
        onRetry: () => ref.read(portfolioControllerProvider.notifier).reload(),
        isEmpty: (fetched) => fetched.data.isEmpty,
        empty: const EmptyView(
          message: AppStrings.noInvestments,
          icon: Icons.pie_chart_outline,
        ),
        data: (fetched) => _PortfolioBody(fetched: fetched),
      ),
    );
  }
}

class _PortfolioBody extends ConsumerWidget {
  const _PortfolioBody({required this.fetched});

  final Fetched<Holdings> fetched;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(visibleHoldingsProvider);
    final savedAt = fetched.cachedAt;
    return RefreshIndicator(
      // POR-04: pull-to-refresh.
      onRefresh: () => ref.read(portfolioControllerProvider.notifier).refresh(),
      child: CustomScrollView(
        key: AppKeys.portfolioList,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            sliver: SliverList.list(
              children: [
                if (savedAt != null) ...[
                  OfflineBanner(savedAt: savedAt),
                  const SizedBox(height: AppSpacing.lg),
                ],
                PortfolioTotalsCard(
                  totals: fetched.data.totals,
                  asOnDate: fetched.data.asOnDate,
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: HoldingsToolbar()),
          if (rows.isEmpty)
            SliverToBoxAdapter(
              child: EmptyView(
                message: AppStrings.noHoldingsInCategory,
                icon: Icons.filter_alt_off_outlined,
                actionLabel: AppStrings.showAllCategories,
                actionKey: AppKeys.portfolioClearFilter,
                onAction: () =>
                    ref.read(holdingsViewProvider.notifier).clearFilter(),
                compact: true,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              sliver: SliverList.separated(
                itemCount: rows.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.lg),
                itemBuilder: (context, i) {
                  final holding = rows[i];
                  return HoldingCard(
                    holding: holding,
                    // POR-03: the folio travels as route `extra`, never in
                    // the URL.
                    onTap: () => context.push(
                      Routes.schemeDetails(holding.schemeCode),
                      extra: holding.folioNumber,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
