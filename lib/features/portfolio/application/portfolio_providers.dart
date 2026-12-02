import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/api_enums.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached_fetch.dart';
import '../../auth/application/session_controller.dart';
import '../data/portfolio_repository.dart';
import '../domain/holding.dart';
import '../domain/holdings_view.dart';
import '../domain/scheme_details.dart';

/// SCR-05: the investor's holdings (POR-01/02). Not autoDispose: Portfolio is
/// a tab root and switching tabs must not refetch (NAV-03). Watching the
/// session means a new login starts fresh.
final holdingsProvider = FutureProvider<Fetched<Holdings>>((ref) {
  requireSignedIn(ref);
  return ref.watch(portfolioRepositoryProvider).fetchHoldings();
});

/// POR-05: the chosen sort and category filter, kept across tab switches.
class HoldingsViewController extends Notifier<HoldingsView> {
  @override
  HoldingsView build() {
    // Each new login starts with the default order.
    ref.watch(currentSessionProvider);
    return HoldingsView.initial;
  }

  void sortBy(HoldingSort sort) => state = state.copyWith(sort: sort);

  /// Null shows every category.
  void filterCategory(AssetCategory? category) =>
      state = state.copyWith(category: () => category);

  void clearFilter() => filterCategory(null);
}

final holdingsViewProvider =
    NotifierProvider<HoldingsViewController, HoldingsView>(
      HoldingsViewController.new,
    );

/// The holdings to show, sorted and filtered (POR-05). Empty until loaded.
final visibleHoldingsProvider = Provider<List<Holding>>((ref) {
  final holdings = ref.watch(
    holdingsProvider.select((v) => v.value?.data.holdings),
  );
  if (holdings == null) return const [];
  return ref.watch(holdingsViewProvider).apply(holdings);
});

/// Categories present in the holdings, for the filter chips.
final holdingCategoriesProvider = Provider<List<AssetCategory>>((ref) {
  final holdings = ref.watch(
    holdingsProvider.select((v) => v.value?.data.holdings),
  );
  return holdings == null ? const [] : HoldingsView.categoriesIn(holdings);
});

/// User intents on the Portfolio screen.
class PortfolioController extends Notifier<void> {
  @override
  void build() {}

  /// POR-04: pull-to-refresh. Completes when the reload settles; a failure is
  /// shown by the screen, not thrown at the refresh indicator.
  Future<void> refresh() => ref
      .refresh(holdingsProvider.future)
      .then<void>((_) {}, onError: (Object _) {});

  /// Retry after an error.
  void reload() => ref.invalidate(holdingsProvider);
}

final portfolioControllerProvider = NotifierProvider<PortfolioController, void>(
  PortfolioController.new,
);

/// Identifies one holding: a scheme in a folio. The folio is null when the
/// screen was opened without one (a restored or deep-linked route); it is
/// then looked up from the holdings.
typedef SchemeRef = ({String schemeCode, String? folioNumber});

/// SCR-06 (SCH-01): always fetched from the API, never built from the list
/// row. Auto-disposed: leaving the screen drops it, so reopening is fresh.
final schemeDetailsProvider = FutureProvider.autoDispose
    .family<Fetched<SchemeDetails>, SchemeRef>((ref, scheme) async {
      requireSignedIn(ref);
      final repository = ref.watch(portfolioRepositoryProvider);
      final folio =
          scheme.folioNumber ?? await _folioFor(ref, scheme.schemeCode);
      return repository.fetchScheme(
        schemeCode: scheme.schemeCode,
        folioNumber: folio,
      );
    });

/// The first folio holding [schemeCode]. SCH-04 when there is none.
Future<String> _folioFor(Ref ref, String schemeCode) async {
  final holdings = (await ref.read(holdingsProvider.future)).data.holdings;
  for (final h in holdings) {
    if (h.schemeCode == schemeCode) return h.folioNumber;
  }
  throw const NotFoundException();
}

/// User intents on the Scheme Details screen.
class SchemeDetailsActions extends Notifier<void> {
  @override
  void build() {}

  void reload(SchemeRef scheme) =>
      ref.invalidate(schemeDetailsProvider(scheme));
}

final schemeDetailsActionsProvider =
    NotifierProvider<SchemeDetailsActions, void>(SchemeDetailsActions.new);
