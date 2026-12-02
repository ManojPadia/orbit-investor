import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/constants/app_constants.dart';
import 'package:orbit_investor/core/enums/api_enums.dart';
import 'package:orbit_investor/core/network/api_exception.dart';
import 'package:orbit_investor/core/network/cached_fetch.dart';
import 'package:orbit_investor/features/auth/application/session_controller.dart';
import 'package:orbit_investor/features/transactions/application/transaction_history_controller.dart';
import 'package:orbit_investor/features/transactions/data/transaction_repository.dart';
import 'package:orbit_investor/features/transactions/domain/transaction.dart';
import 'package:orbit_investor/features/transactions/domain/transaction_filter.dart';

import '../../helpers/home_fakes.dart';
import '../../helpers/test_overrides.dart';

const _size = AppConstants.transactionPageSize;

TransactionPage _page(int page, {bool hasMore = true, int count = _size}) =>
    samplePage(
      count: count,
      page: page,
      pageSize: _size,
      hasMore: hasMore,
      prefix: 'P${page}_',
    );

void main() {
  late FakeTransactionRepository repo;

  ProviderContainer makeContainer({bool signedIn = true}) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        currentSessionProvider.overrideWithValue(
          signedIn ? demoSession() : null,
        ),
        transactionRepositoryProvider.overrideWithValue(repo),
      ],
    );
    // Keep the auto-disposed providers alive, like the open screen does.
    c.listen(transactionHistoryProvider, (_, _) {});
    addTearDown(c.dispose);
    return c;
  }

  TransactionHistoryController controller(ProviderContainer c) =>
      c.read(transactionHistoryProvider.notifier);

  TransactionHistoryState state(ProviderContainer c) =>
      c.read(transactionHistoryProvider).requireValue;

  setUp(() {
    repo = FakeTransactionRepository(Script.data(_page(1)))
      ..pageScripts[2] = Script.data(_page(2))
      ..pageScripts[3] = Script.data(_page(3, hasMore: false, count: 3));
  });

  test('TXN-01: loads page 1 with the brief page size', () async {
    final c = makeContainer();
    final s = await c.read(transactionHistoryProvider.future);
    expect(repo.requested.single, (page: 1, pageSize: 10));
    expect(s.items, hasLength(10));
    expect(s.hasMore, isTrue);
    expect(s.canLoadMore, isTrue);
    expect(s.reachedEnd, isFalse);
  });

  test('TXN-02: pages are appended in order until the last one', () async {
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    await controller(c).loadMore();
    await controller(c).loadMore();

    final s = state(c);
    expect(repo.requested.map((r) => r.page), [1, 2, 3]);
    expect(s.items, hasLength(23));
    expect(s.items.first.transactionId, 'P1_0');
    expect(s.items.last.transactionId, 'P3_2');
    expect(s.reachedEnd, isTrue);

    // TXN-02: after the last page, no more requests.
    await controller(c).loadMore();
    expect(repo.calls, 3);
  });

  test('TXN-02: the same page is never requested twice at once', () async {
    final pending = Completer<Fetched<TransactionPage>>();
    repo.pageScripts[2] = Script.pending(pending);
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);

    final first = controller(c).loadMore();
    expect(state(c).isLoadingMore, isTrue);
    await controller(c).loadMore();
    await controller(c).loadMore();
    expect(repo.requested.map((r) => r.page), [1, 2]);

    pending.complete(Fetched(_page(2)));
    await first;
    expect(state(c).isLoadingMore, isFalse);
    expect(state(c).items, hasLength(20));
  });

  test('TXN-03: a later page failure keeps the rows; Retry recovers', () async {
    repo.pageScripts[2] = Script.error(const ServerException(503));
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    await controller(c).loadMore();

    var s = state(c);
    expect(c.read(transactionHistoryProvider).hasError, isFalse);
    expect(s.items, hasLength(10));
    expect(s.pageError, isA<ServerException>());
    expect(s.isLoadingMore, isFalse);

    // Scrolling again does not retry on its own: only the Retry button does.
    await controller(c).loadMore();
    expect(repo.calls, 2);

    repo.pageScripts[2] = Script.data(_page(2));
    await controller(c).retryLoadMore();
    s = state(c);
    expect(s.pageError, isNull);
    expect(s.items, hasLength(20));
    expect(repo.requested.map((r) => r.page), [1, 2, 2]);
  });

  test('TXN-03: a first-page failure is the provider error', () async {
    repo.script = Script.error(const NoInternetException());
    final c = makeContainer();
    await expectLater(
      c.read(transactionHistoryProvider.future),
      throwsA(isA<NoInternetException>()),
    );

    repo.script = Script.data(_page(1));
    controller(c).retry();
    final s = await c.read(transactionHistoryProvider.future);
    expect(s.items, hasLength(10));
  });

  test('TXN-04: refresh starts again from page 1', () async {
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    await controller(c).loadMore();
    expect(state(c).items, hasLength(20));

    await controller(c).refresh();
    expect(repo.requested.map((r) => r.page), [1, 2, 1]);
    expect(state(c).items, hasLength(10));
    expect(state(c).lastPage, 1);
  });

  test('a page that arrives after a refresh is dropped', () async {
    final pending = Completer<Fetched<TransactionPage>>();
    repo.pageScripts[2] = Script.pending(pending);
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);

    final late = controller(c).loadMore();
    await controller(c).refresh();
    pending.complete(Fetched(_page(2)));
    await late;

    expect(state(c).items, hasLength(10));
    expect(state(c).lastPage, 1);
  });

  test('TXN-05: a filter change reloads page 1 with the filter', () async {
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    await controller(c).loadMore();

    controller(c).setType(TransactionType.sip);
    var s = await c.read(transactionHistoryProvider.future);
    expect(repo.requested.last.page, 1);
    expect(
      repo.filters.last,
      const TransactionFilter(type: TransactionType.sip),
    );
    expect(s.filter.type, TransactionType.sip);
    expect(s.items, hasLength(10));

    controller(c).setStatus(TransactionStatus.failed);
    s = await c.read(transactionHistoryProvider.future);
    expect(
      repo.filters.last,
      const TransactionFilter(
        type: TransactionType.sip,
        status: TransactionStatus.failed,
      ),
    );

    // The next page keeps the same filter.
    await controller(c).loadMore();
    expect(repo.requested.last.page, 2);
    expect(repo.filters.last.status, TransactionStatus.failed);

    controller(c).clearFilters();
    s = await c.read(transactionHistoryProvider.future);
    expect(s.filter.isActive, isFalse);
  });

  test('an empty list is empty, with nothing more to load', () async {
    repo.script = Script.data(_page(1, count: 0, hasMore: false));
    final c = makeContainer();
    final s = await c.read(transactionHistoryProvider.future);
    expect(s.isEmpty, isTrue);
    expect(s.canLoadMore, isFalse);
    expect(s.reachedEnd, isFalse);
  });

  test('an empty page ends the list even if the server says hasMore', () async {
    repo.pageScripts[2] = Script.data(_page(2, count: 0));
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    await controller(c).loadMore();
    expect(state(c).hasMore, isFalse);
    await controller(c).loadMore();
    expect(repo.calls, 2);
  });

  test('rows that shifted onto the next page are not shown twice', () async {
    repo.pageScripts[2] = Script.data(
      TransactionPage(
        items: [sampleTransaction('P1_9'), sampleTransaction('NEW')],
        page: 2,
        pageSize: _size,
        totalItems: 12,
        hasMore: false,
      ),
    );
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    await controller(c).loadMore();
    final ids = state(c).items.map((t) => t.transactionId).toList();
    expect(ids, hasLength(11));
    expect(ids.toSet(), hasLength(11));
    expect(ids.last, 'NEW');
  });

  test('offline pages carry the oldest cache time', () async {
    final older = DateTime(2026, 11, 20, 9);
    final newer = DateTime(2026, 11, 21, 9);
    repo
      ..script = Script.data(_page(1))
      ..pageScripts[2] = Script.data(_page(2));
    final c = makeContainer();
    await c.read(transactionHistoryProvider.future);
    expect(state(c).cachedAt, isNull);

    repo.pageScripts[2] = Script.cached(_page(2), older);
    await controller(c).loadMore();
    expect(state(c).cachedAt, older);

    repo.pageScripts[3] = Script.cached(_page(3, hasMore: false), newer);
    await controller(c).loadMore();
    expect(state(c).cachedAt, older);
  });

  test('signed out: no request is sent', () async {
    final c = makeContainer(signedIn: false);
    await expectLater(
      c.read(transactionHistoryProvider.future),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(repo.calls, 0);
  });
}
