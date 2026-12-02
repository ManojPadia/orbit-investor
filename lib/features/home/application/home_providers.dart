import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached_fetch.dart';
import '../../auth/application/session_controller.dart';
import '../../calculator/application/calculator_mode_controller.dart';
import '../../calculator/domain/calculator_mode.dart';
import '../../portfolio/data/portfolio_repository.dart';
import '../../portfolio/domain/portfolio_summary.dart';
import '../../sips/data/sip_repository.dart';
import '../../sips/domain/sip.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/transaction.dart';

// HOM-15: three independent providers, one per data source. Each Home section
// watches only its own, so all three requests start together on first build
// and each section has its own loading / error / empty state; a failure in
// one never blocks the others.
//
// None is autoDispose: Home is a tab root, and switching tabs must not
// refetch (NAV-03). Each watches the session, so every new login starts
// fresh instead of showing the previous session's data.

/// Throws when signed out, so a provider rebuilt by logout never sends a
/// request without a session (the router is already leaving Home).
void _requireSignedIn(Ref ref) {
  if (ref.watch(currentSessionProvider) == null) {
    throw const UnauthorizedException();
  }
}

/// A · Portfolio summary + performance + allocation (5.2).
final portfolioSummaryProvider = FutureProvider<Fetched<PortfolioSummary>>((
  ref,
) {
  _requireSignedIn(ref);
  return ref.watch(portfolioRepositoryProvider).fetchSummary();
});

/// D · Active SIPs (5.7).
final activeSipsProvider = FutureProvider<Fetched<ActiveSips>>((ref) {
  _requireSignedIn(ref);
  return ref.watch(sipRepositoryProvider).fetchActiveSips();
});

/// E · The latest transactions (5.5), first page only (HOM-12).
final recentTransactionsProvider =
    FutureProvider<Fetched<List<TransactionSummary>>>((ref) async {
      _requireSignedIn(ref);
      final fetched = await ref
          .watch(transactionRepositoryProvider)
          .fetchPage(
            page: 1,
            pageSize: AppConstants.homeRecentTransactionCount,
          );
      return Fetched(fetched.data.items, cachedAt: fetched.cachedAt);
    });

/// When any Home section is showing cached (offline) data, the oldest save
/// time among them; null when everything is fresh.
final homeOfflineSinceProvider = Provider<DateTime?>((ref) {
  final times = [
    ref.watch(portfolioSummaryProvider).value?.cachedAt,
    ref.watch(activeSipsProvider).value?.cachedAt,
    ref.watch(recentTransactionsProvider).value?.cachedAt,
  ].whereType<DateTime>().toList()..sort();
  return times.firstOrNull;
});

/// User intents on the Home screen. Widgets call these instead of touching
/// providers directly.
class HomeController extends Notifier<void> {
  @override
  void build() {}

  /// HOM-16: pull-to-refresh reloads all three sections together. Completes
  /// when all have settled; each failure is shown by its own section.
  Future<void> refreshAll() => Future.wait([
    _settle(ref.refresh(portfolioSummaryProvider.future)),
    _settle(ref.refresh(activeSipsProvider.future)),
    _settle(ref.refresh(recentTransactionsProvider.future)),
  ]);

  /// HOM-15: Retry reloads only the failed section.
  void reloadSummary() => ref.invalidate(portfolioSummaryProvider);
  void reloadSips() => ref.invalidate(activeSipsProvider);
  void reloadTransactions() => ref.invalidate(recentTransactionsProvider);

  /// HOM-10: the empty "My SIPs" button opens the Calculator in SIP mode.
  /// The caller then switches to the Calculator tab.
  void prepareSipCalculator() =>
      ref.read(calculatorModeProvider.notifier).select(CalculatorMode.sip);

  static Future<void> _settle(Future<Object?> future) =>
      future.then<void>((_) {}, onError: (Object _) {});
}

final homeControllerProvider = NotifierProvider<HomeController, void>(
  HomeController.new,
);

/// HOM-05 privacy mask: whether amounts on the summary card are hidden.
/// Kept for the whole session (not autoDispose), so it survives tab switches.
class AmountVisibilityController extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final amountsHiddenProvider =
    NotifierProvider<AmountVisibilityController, bool>(
      AmountVisibilityController.new,
    );
