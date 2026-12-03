import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/router.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/data/network/mock/mock_server_config.dart';
import 'package:orbit_investor/core/presentation/format/formatters.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/features/portfolio/di.dart';
import 'package:orbit_investor/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:orbit_investor/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:orbit_investor/features/portfolio/presentation/screens/scheme_details_screen.dart';
import 'package:orbit_investor/features/portfolio/presentation/widgets/holding_card.dart';

import '../../../helpers/home_fakes.dart';
import '../../../helpers/test_overrides.dart';
import '../../../helpers/transactions_harness.dart';

/// SCR-05 / SCR-06 on the whole stack: router, Dio, interceptors and the
/// mock backend with the real `assets/mock/` data.
void main() {
  const latency = Duration(milliseconds: 50);

  Future<ProviderContainer> pumpPortfolio(
    WidgetTester tester, {
    MockServerConfig config = const MockServerConfig(latency: latency),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: testOverrides(
          initialSession: demoSession(),
          serverConfig: config,
        ),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(OrbitApp)));
    c.read(routerProvider).go(Routes.portfolio);
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> tearDownApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Finder card(String code, String folio) =>
      find.byKey(AppKeys.holdingCard(code, folio));

  Finder listScrollable() => find
      .descendant(
        of: find.byKey(AppKeys.portfolioList),
        matching: find.byType(Scrollable),
      )
      .first;

  /// Scrolls the holding fully into view, then opens it.
  Future<void> openCard(WidgetTester tester, String code, String folio) async {
    await tester.scrollUntilVisible(
      card(code, folio),
      300,
      scrollable: listScrollable(),
    );
    await tester.ensureVisible(card(code, folio));
    await tester.pumpAndSettle();
    await tester.tap(card(code, folio));
    await tester.pumpAndSettle();
  }

  List<String> visibleCardOrder(WidgetTester tester) => tester
      .widgetList<HoldingCard>(find.byType(HoldingCard))
      .map((c) => c.holding.schemeCode)
      .toList();

  testWidgets('POR-01/02: totals and every holding, as the API sent them', (
    tester,
  ) async {
    useTallView(tester);
    await pumpPortfolio(tester);

    expect(find.byKey(AppKeys.portfolioTotals), findsOneWidget);
    expect(find.text(Fmt.money(510279.27)), findsOneWidget);
    expect(find.text('4'), findsOneWidget); // schemes
    expect(find.text('2'), findsOneWidget); // folios
    expect(visibleCardOrder(tester), ['S101', 'S102', 'S103', 'S104']);
    expect(find.text(AppStrings.sipActive.toUpperCase()), findsNWidgets(3));
    expect(find.text(Fmt.money(182929.47)), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('POR-05: sort by name and filter by category', (tester) async {
    useTallView(tester);
    await pumpPortfolio(tester);

    await tester.tap(find.byKey(AppKeys.portfolioSortMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.holdingSort('name')));
    await tester.pumpAndSettle();
    expect(visibleCardOrder(tester), ['S104', 'S102', 'S101', 'S103']);

    await tester.tap(find.byKey(AppKeys.categoryFilter('debt')));
    await tester.pumpAndSettle();
    expect(visibleCardOrder(tester), ['S103']);
    // Filtering never changes the totals.
    expect(find.text(Fmt.money(510279.27)), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.categoryFilter('all')));
    await tester.pumpAndSettle();
    expect(find.byType(HoldingCard), findsNWidgets(4));
    await tearDownApp(tester);
  });

  testWidgets('POR-03 / SCH-02 / SCH-03: a holding opens its details', (
    tester,
  ) async {
    useTallView(tester);
    await pumpPortfolio(tester);

    await openCard(tester, 'S101', '1023456789');
    expect(find.byType(SchemeDetailsScreen), findsOneWidget);
    expect(find.text(AppStrings.riskLabel('Very High').toUpperCase()),
        findsOneWidget);
    expect(find.text(Fmt.units(1785.432)), findsOneWidget);
    expect(find.text('84.0133'), findsOneWidget);
    expect(find.byKey(AppKeys.schemeNavChart), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(AppKeys.schemeActiveSip),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(AppKeys.schemeDetailsBody),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('SIP000781'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('SCH-03: no Active SIP card for a folio without one', (
    tester,
  ) async {
    useTallView(tester);
    await pumpPortfolio(tester);
    await openCard(tester, 'S103', '2034567891');

    expect(find.byType(SchemeDetailsScreen), findsOneWidget);
    expect(find.text(AppStrings.fundInfoSection), findsOneWidget);
    expect(find.byKey(AppKeys.schemeActiveSip), findsNothing);
    await tearDownApp(tester);
  });

  testWidgets('SCH-04: an unknown scheme says so and goes back', (
    tester,
  ) async {
    final c = await pumpPortfolio(tester);
    c.read(routerProvider).go(Routes.schemeDetails('S999'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.schemeNotFound), findsOneWidget);
    expect(find.text(AppStrings.retry), findsNothing);
    await tester.tap(find.byKey(AppKeys.schemeNotFoundBack));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioScreen), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('POR-04: a failure shows Retry, which loads the holdings', (
    tester,
  ) async {
    final c = await pumpPortfolio(
      tester,
      config: const MockServerConfig(
        latency: latency,
        failure: SimulatedFailure.serverError,
        target: MockEndpointGroup.holdings,
      ),
    );
    expect(find.text(AppStrings.errorServer), findsOneWidget);

    c
        .read(mockServerConfigProvider.notifier)
        .update(const MockServerConfig(latency: latency));
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();
    expect(find.byType(HoldingCard), findsWidgets);
    await tearDownApp(tester);
  });

  testWidgets('POR-04: no holdings shows the empty message', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...testOverrides(initialSession: demoSession()),
          portfolioRepositoryProvider.overrideWithValue(
            FakePortfolioRepository(
              Script.data(sampleSummary()),
              holdingsScript: Script.data(sampleHoldings(holdings: [])),
            ),
          ),
        ],
        child: const MaterialApp(home: PortfolioScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noInvestments), findsOneWidget);
    expect(find.byType(HoldingCard), findsNothing);
  });

  // Default view size: RefreshIndicator arms after a drag of a quarter of the
  // viewport height, which a tall test view would put out of reach.
  testWidgets('POR-04: pull-to-refresh fetches again', (tester) async {
    final repo = FakePortfolioRepository(Script.data(sampleSummary()));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...testOverrides(initialSession: demoSession()),
          portfolioRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: PortfolioScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.holdingsCalls, 1);

    await tester.fling(
      find.byKey(AppKeys.portfolioList),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(repo.holdingsCalls, 2);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(PortfolioScreen)),
      ).read(holdingsProvider).hasValue,
      isTrue,
    );
  });

  for (final size in const [Size(360, 640), Size(430, 932)]) {
    testWidgets('layout fits ${size.width.toInt()}x${size.height.toInt()} '
        'at text scale 1.3', (tester) async {
      usePhoneView(tester, size);
      await pumpPortfolio(tester);
      await openCard(tester, 'S104', '2034567891');
      await tester.scrollUntilVisible(
        find.text(AppStrings.fundInfoSection),
        300,
        scrollable: find
            .descendant(
              of: find.byKey(AppKeys.schemeDetailsBody),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.takeException(), isNull);
      await tearDownApp(tester);
    });
  }
}
