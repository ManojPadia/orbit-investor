import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../auth/presentation/providers/session_controller.dart';
import '../../di.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_filter.dart';
import '../../domain/usecases/get_transaction_page.dart';

/// What Transaction History shows once the first page has loaded.
///
/// A failure on page 1 is the provider's own `AsyncError` (full-screen error,
/// TXN-03). A failure on a later page lands in [pageError] instead, so the
/// rows already loaded stay on screen with an inline Retry.
class TransactionHistoryState {
  const TransactionHistoryState({
    required this.filter,
    required this.items,
    required this.lastPage,
    required this.hasMore,
    this.isLoadingMore = false,
    this.pageError,
    this.cachedAt,
  });

  final TransactionFilter filter;
  final List<TransactionSummary> items;

  /// The last page appended to [items] (1-based).
  final int lastPage;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the next page failed; cleared by Retry.
  final Object? pageError;

  /// When any loaded page came from the offline cache, the oldest save time.
  final DateTime? cachedAt;

  bool get isEmpty => items.isEmpty;

  /// TXN-02: true only when another page exists and nothing is in flight or
  /// waiting for Retry, so the same page is never requested twice at once.
  bool get canLoadMore => hasMore && !isLoadingMore && pageError == null;

  /// "End of list" shows once the last page is in.
  bool get reachedEnd => !hasMore && items.isNotEmpty;

  TransactionHistoryState copyWith({
    List<TransactionSummary>? items,
    int? lastPage,
    bool? hasMore,
    bool? isLoadingMore,
    Object? pageError,
    bool clearPageError = false,
    DateTime? cachedAt,
  }) => TransactionHistoryState(
    filter: filter,
    items: items ?? this.items,
    lastPage: lastPage ?? this.lastPage,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    pageError: clearPageError ? null : pageError ?? this.pageError,
    cachedAt: cachedAt ?? this.cachedAt,
  );
}

/// TXN-05: the chips' current selection. Auto-disposed with the screen, so
/// History always opens unfiltered.
class TransactionFilterController extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() => TransactionFilter.none;

  void setType(TransactionType? type) => state = state.withType(type);

  void setStatus(TransactionStatus? status) => state = state.withStatus(status);

  void clear() => state = TransactionFilter.none;
}

final transactionFilterProvider =
    NotifierProvider.autoDispose<
      TransactionFilterController,
      TransactionFilter
    >(TransactionFilterController.new);

/// SCR-03 infinite list (TXN-01..05).
///
/// `build` loads page 1 for the current filter; changing the filter or
/// pulling to refresh rebuilds it, which resets the list to page 1. Later
/// pages are appended by [loadMore].
class TransactionHistoryController
    extends AsyncNotifier<TransactionHistoryState> {
  /// Bumped on every rebuild, so a later page that arrives after a refresh or
  /// filter change is dropped instead of being appended to the new list.
  int _generation = 0;

  GetTransactionPage get _getPage => ref.read(getTransactionPageProvider);

  @override
  Future<TransactionHistoryState> build() async {
    requireSignedIn(ref);
    final filter = ref.watch(transactionFilterProvider);
    _generation++;
    final fetched = await ref.watch(getTransactionPageProvider)(
      TransactionPageParams(
        page: 1,
        pageSize: AppConstants.transactionPageSize,
        filter: filter,
      ),
    );
    final page = fetched.data;
    return TransactionHistoryState(
      filter: filter,
      items: page.items,
      lastPage: 1,
      // An empty page ends the list even if the server says otherwise, so a
      // misbehaving backend can't cause endless requests.
      hasMore: page.hasMore && page.items.isNotEmpty,
      cachedAt: fetched.cachedAt,
    );
  }

  /// TXN-02: loads the next page when the user nears the end of the list.
  /// Safe to call repeatedly: it does nothing while a page is in flight, after
  /// the last page, after a failure (until [retryLoadMore]) or while page 1
  /// is reloading.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || state.isLoading || !current.canLoadMore) return;

    final generation = _generation;
    final nextPage = current.lastPage + 1;
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final fetched = await _getPage(
        TransactionPageParams(
          page: nextPage,
          pageSize: AppConstants.transactionPageSize,
          filter: current.filter,
        ),
      );
      if (!_isCurrent(generation)) return;
      state = AsyncData(
        _append(state.requireValue, nextPage, fetched.data, fetched.cachedAt),
      );
    } on Object catch (error) {
      if (!_isCurrent(generation)) return;
      AppLogger.debug('Transaction page failed: ${error.runtimeType}');
      state = AsyncData(
        state.requireValue.copyWith(isLoadingMore: false, pageError: error),
      );
    }
  }

  /// TXN-03: the inline Retry under the loaded rows.
  Future<void> retryLoadMore() {
    final current = state.value;
    if (current == null || current.pageError == null) return Future.value();
    state = AsyncData(current.copyWith(clearPageError: true));
    return loadMore();
  }

  /// TXN-04: pull-to-refresh starts again from page 1 with the same filter.
  /// Completes when the reload settles; a failure is shown by the screen.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // Shown as the full-screen error state.
    }
  }

  /// Full-screen Retry after page 1 failed.
  void retry() => ref.invalidateSelf();

  // TXN-05: every filter change goes back to page 1 (the filter provider
  // rebuilds this one).
  void setType(TransactionType? type) =>
      ref.read(transactionFilterProvider.notifier).setType(type);

  void setStatus(TransactionStatus? status) =>
      ref.read(transactionFilterProvider.notifier).setStatus(status);

  void clearFilters() => ref.read(transactionFilterProvider.notifier).clear();

  bool _isCurrent(int generation) =>
      ref.mounted && generation == _generation && state.hasValue;

  static TransactionHistoryState _append(
    TransactionHistoryState current,
    int page,
    TransactionPage next,
    DateTime? cachedAt,
  ) {
    // Rows can shift between requests (a new transaction arrives); never show
    // the same transaction twice.
    final seen = {for (final t in current.items) t.transactionId};
    final fresh = next.items.where((t) => seen.add(t.transactionId));
    final oldest = [current.cachedAt, cachedAt].whereType<DateTime>().toList()
      ..sort();
    return current.copyWith(
      items: [...current.items, ...fresh],
      lastPage: page,
      hasMore: next.hasMore && next.items.isNotEmpty,
      isLoadingMore: false,
      cachedAt: oldest.firstOrNull,
    );
  }
}

final transactionHistoryProvider =
    AsyncNotifierProvider.autoDispose<
      TransactionHistoryController,
      TransactionHistoryState
    >(TransactionHistoryController.new);
