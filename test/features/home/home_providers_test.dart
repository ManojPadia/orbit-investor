import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/network/api_exception.dart';
import 'package:orbit_investor/core/network/cached_fetch.dart';
import 'package:orbit_investor/features/auth/application/session_controller.dart';
import 'package:orbit_investor/features/calculator/application/calculator_mode_controller.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/home/application/home_providers.dart';
import 'package:orbit_investor/features/portfolio/data/portfolio_repository.dart';
import 'package:orbit_investor/features/portfolio/domain/portfolio_summary.dart';
import 'package:orbit_investor/features/sips/data/sip_repository.dart';
import 'package:orbit_investor/features/transactions/data/transaction_repository.dart';

import '../../helpers/home_fakes.dart';
import '../../helpers/test_overrides.dart';

void main() {
  late FakePortfolioRepository portfolio;
  late FakeSipRepository sips;
  late FakeTransactionRepository transactions;

  ProviderContainer makeContainer({bool signedIn = true}) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        currentSessionProvider.overrideWithValue(
          signedIn ? demoSession() : null,
        ),
        portfolioRepositoryProvider.overrideWithValue(portfolio),
        sipRepositoryProvider.overrideWithValue(sips),
        transactionRepositoryProvider.overrideWithValue(transactions),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Keeps all three providers alive, like the Home screen does.
  void listenAll(ProviderContainer c) {
    c
      ..listen(portfolioSummaryProvider, (_, _) {})
      ..listen(activeSipsProvider, (_, _) {})
      ..listen(recentTransactionsProvider, (_, _) {});
  }

  setUp(() {
    portfolio = FakePortfolioRepository(Script.data(sampleSummary()));
    sips = FakeSipRepository(Script.data(sampleSips()));
    transactions = FakeTransactionRepository(Script.data(samplePage()));
  });

  test(
    'HOM-15: the three requests start together, not one after another',
    () async {
      final pending = Completer<Fetched<PortfolioSummary>>();
      portfolio.script = Script.pending(pending);
      final c = makeContainer();
      listenAll(c);

      // The summary has not answered, yet the others were already requested.
      expect(portfolio.calls, 1);
      expect(sips.calls, 1);
      expect(transactions.calls, 1);
      await c.read(activeSipsProvider.future);
      expect(c.read(portfolioSummaryProvider).isLoading, isTrue);
      pending.complete(Fetched(sampleSummary()));
    },
  );

  test('HOM-12: recent transactions ask for the first page of five', () async {
    final c = makeContainer();
    final r = await c.read(recentTransactionsProvider.future);
    expect(transactions.requested.single, (page: 1, pageSize: 5));
    expect(r.data, hasLength(5));
  });

  test('HOM-15: one failing source leaves the others intact', () async {
    sips.script = Script.error(const ServerException(500));
    final c = makeContainer();
    listenAll(c);
    await c.read(portfolioSummaryProvider.future);
    await c.read(recentTransactionsProvider.future);
    await expectLater(
      c.read(activeSipsProvider.future),
      throwsA(isA<ServerException>()),
    );

    expect(c.read(portfolioSummaryProvider).hasValue, isTrue);
    expect(c.read(recentTransactionsProvider).hasValue, isTrue);
    expect(c.read(activeSipsProvider).error, isA<ServerException>());
  });

  test('HOM-15: Retry reloads only that section', () async {
    sips.script = Script.error(const ServerException(500));
    final c = makeContainer();
    listenAll(c);
    await expectLater(c.read(activeSipsProvider.future), throwsA(anything));
    await c.read(portfolioSummaryProvider.future);
    await c.read(recentTransactionsProvider.future);

    sips.script = Script.data(sampleSips());
    c.read(homeControllerProvider.notifier).reloadSips();
    await c.read(activeSipsProvider.future);

    expect(sips.calls, 2);
    expect(portfolio.calls, 1);
    expect(transactions.calls, 1);
    expect(c.read(activeSipsProvider).value?.data.sips, hasLength(1));
  });

  test('reloadSummary and reloadTransactions are independent too', () async {
    final c = makeContainer();
    listenAll(c);
    await c.read(portfolioSummaryProvider.future);
    await c.read(recentTransactionsProvider.future);

    c.read(homeControllerProvider.notifier).reloadSummary();
    await c.read(portfolioSummaryProvider.future);
    c.read(homeControllerProvider.notifier).reloadTransactions();
    await c.read(recentTransactionsProvider.future);

    expect(portfolio.calls, 2);
    expect(transactions.calls, 2);
    expect(sips.calls, 1);
  });

  test('HOM-16: refreshAll reloads all three and survives failures', () async {
    final c = makeContainer();
    listenAll(c);
    await c.read(portfolioSummaryProvider.future);
    await c.read(activeSipsProvider.future);
    await c.read(recentTransactionsProvider.future);

    transactions.script = Script.error(const TimeoutException());
    await c.read(homeControllerProvider.notifier).refreshAll();

    expect(portfolio.calls, 2);
    expect(sips.calls, 2);
    expect(transactions.calls, 2);
    expect(c.read(recentTransactionsProvider).error, isA<TimeoutException>());
  });

  test('signed out: providers fail without calling the API', () async {
    final c = makeContainer(signedIn: false);
    await expectLater(
      c.read(portfolioSummaryProvider.future),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(portfolio.calls, 0);
  });

  test('a new login refetches instead of showing old data', () async {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...testOverrides(initialSession: demoSession()),
        portfolioRepositoryProvider.overrideWithValue(portfolio),
      ],
    );
    addTearDown(c.dispose);
    c.listen(portfolioSummaryProvider, (_, _) {});
    await c.read(portfolioSummaryProvider.future);
    expect(portfolio.calls, 1);

    await c.read(sessionControllerProvider.notifier).logout();
    await c.read(sessionControllerProvider.notifier).signIn(demoSession());
    await c.read(portfolioSummaryProvider.future);
    expect(portfolio.calls, 2);
  });

  test(
    'offline notice shows the oldest cached time, null when fresh',
    () async {
      final older = DateTime(2026, 11, 1);
      final newer = DateTime(2026, 11, 2);
      portfolio.script = Script.data(sampleSummary());
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          currentSessionProvider.overrideWithValue(demoSession()),
          portfolioRepositoryProvider.overrideWithValue(portfolio),
          sipRepositoryProvider.overrideWithValue(sips),
          transactionRepositoryProvider.overrideWithValue(transactions),
        ],
      );
      addTearDown(c.dispose);
      listenAll(c);
      await c.read(portfolioSummaryProvider.future);
      await c.read(activeSipsProvider.future);
      await c.read(recentTransactionsProvider.future);
      expect(c.read(homeOfflineSinceProvider), isNull);

      sips.script = _cached(sampleSips(), newer);
      transactions.script = _cached(samplePage(), older);
      await c.read(homeControllerProvider.notifier).refreshAll();
      expect(c.read(homeOfflineSinceProvider), older);
    },
  );

  test('HOM-10: prepareSipCalculator selects SIP mode', () {
    final c = makeContainer();
    c.read(calculatorModeProvider.notifier).select(CalculatorMode.lumpsum);
    c.read(homeControllerProvider.notifier).prepareSipCalculator();
    expect(c.read(calculatorModeProvider), CalculatorMode.sip);
  });

  test('HOM-05: the privacy mask toggles', () {
    final c = makeContainer();
    expect(c.read(amountsHiddenProvider), isFalse);
    c.read(amountsHiddenProvider.notifier).toggle();
    expect(c.read(amountsHiddenProvider), isTrue);
    c.read(amountsHiddenProvider.notifier).toggle();
    expect(c.read(amountsHiddenProvider), isFalse);
  });
}

Script<T> _cached<T>(T value, DateTime at) => Script.pending(
  Completer<Fetched<T>>()..complete(Fetched(value, cachedAt: at)),
);
