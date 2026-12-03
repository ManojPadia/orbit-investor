import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/features/auth/domain/entities/session.dart';
import 'package:orbit_investor/features/auth/presentation/providers/session_controller.dart';
import 'package:orbit_investor/features/portfolio/di.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/holdings_view.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/scheme_details.dart';
import 'package:orbit_investor/features/portfolio/presentation/providers/portfolio_providers.dart';

import '../../../helpers/home_fakes.dart';
import '../../../helpers/test_overrides.dart';

void main() {
  late FakePortfolioRepository repo;

  final holdings = sampleHoldings(
    holdings: [
      sampleHolding(code: 'S101', name: 'Zeta', current: 100),
      sampleHolding(
        code: 'S103',
        name: 'Alpha',
        folio: '2034567891',
        current: 50,
        category: AssetCategory.debt,
      ),
    ],
  );

  const scheme = SchemeDetails(
    schemeCode: 'S103',
    schemeName: 'Alpha',
    category: AssetCategory.debt,
    subCategory: '',
    plan: SchemePlan.direct,
    option: SchemeOption.growth,
    riskLevel: RiskLevel.low,
    holding: SchemeHolding(
      folioNumber: '2034567891',
      units: 1,
      averageNav: 1,
      currentNav: 1,
      navDate: null,
      investedAmount: 1,
      currentValue: 1,
      returns: 0,
      absoluteReturnPercent: 0,
    ),
    fundInfo: FundInfo(),
  );

  ProviderContainer makeContainer({Session? session}) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        currentSessionProvider.overrideWithValue(session ?? demoSession()),
        portfolioRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    repo = FakePortfolioRepository(
      Script.data(sampleSummary()),
      holdingsScript: Script.data(holdings),
      schemeScript: Script.data(scheme),
    );
  });

  test('NAV-03: holdings load once and stay loaded', () async {
    final c = makeContainer();
    await c.read(holdingsProvider.future);
    await c.read(holdingsProvider.future);
    expect(repo.holdingsCalls, 1);
  });

  test('POR-04: refresh refetches and never throws', () async {
    final c = makeContainer();
    c.listen(holdingsProvider, (_, _) {});
    await c.read(holdingsProvider.future);
    repo.holdingsScript = Script.error(const ServerFailure(500));
    await c.read(portfolioControllerProvider.notifier).refresh();
    expect(repo.holdingsCalls, 2);
    expect(c.read(holdingsProvider).error, isA<ServerFailure>());
  });

  test('POR-05: visible holdings follow the sort and filter', () async {
    final c = makeContainer();
    c.listen(visibleHoldingsProvider, (_, _) {});
    await c.read(holdingsProvider.future);
    List<String> codes() =>
        c.read(visibleHoldingsProvider).map((h) => h.schemeCode).toList();

    expect(codes(), ['S101', 'S103']);
    c.read(holdingsViewProvider.notifier).sortBy(HoldingSort.name);
    expect(codes(), ['S103', 'S101']);
    c.read(holdingsViewProvider.notifier).filterCategory(AssetCategory.equity);
    expect(codes(), ['S101']);
    c.read(holdingsViewProvider.notifier).clearFilter();
    expect(codes(), hasLength(2));
    expect(c.read(holdingCategoriesProvider), [
      AssetCategory.equity,
      AssetCategory.debt,
    ]);
  });

  group('SCH-01 scheme details', () {
    test('uses the folio it was given', () async {
      final c = makeContainer();
      await c.read(
        schemeDetailsProvider((
          schemeCode: 'S103',
          folioNumber: '2034567891',
        )).future,
      );
      expect(repo.schemeRequests, [('S103', '2034567891')]);
      expect(repo.holdingsCalls, 0);
    });

    test('without a folio, looks it up from the holdings', () async {
      final c = makeContainer();
      await c.read(
        schemeDetailsProvider((schemeCode: 'S103', folioNumber: null)).future,
      );
      expect(repo.schemeRequests, [('S103', '2034567891')]);
    });

    test('SCH-04: a scheme not held at all is NotFound', () async {
      final c = makeContainer();
      final sub = c.listen(
        schemeDetailsProvider((schemeCode: 'S999', folioNumber: null)),
        (_, _) {},
      );
      await expectLater(
        c.read(
          schemeDetailsProvider((schemeCode: 'S999', folioNumber: null)).future,
        ),
        throwsA(isA<NotFoundFailure>()),
      );
      sub.close();
      expect(repo.schemeRequests, isEmpty);
    });
  });
}
