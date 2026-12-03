import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investor/core/domain/fetched.dart';
import 'package:orbit_investor/core/domain/usecase.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/holding.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/portfolio_summary.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/scheme_details.dart';
import 'package:orbit_investor/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:orbit_investor/features/portfolio/domain/usecases/get_holdings.dart';
import 'package:orbit_investor/features/portfolio/domain/usecases/get_portfolio_summary.dart';
import 'package:orbit_investor/features/portfolio/domain/usecases/get_scheme_details.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _FakeSummary extends Fake implements PortfolioSummary {}

class _FakeHoldings extends Fake implements Holdings {}

class _FakeScheme extends Fake implements SchemeDetails {}

void main() {
  late _MockPortfolioRepository repo;

  setUp(() => repo = _MockPortfolioRepository());

  test('GetPortfolioSummary returns the repository summary', () async {
    final fetched = Fetched<PortfolioSummary>(_FakeSummary());
    when(repo.fetchSummary).thenAnswer((_) async => fetched);
    expect(await GetPortfolioSummary(repo)(const NoParams()), same(fetched));
  });

  test('GetHoldings returns the repository holdings', () async {
    final fetched = Fetched<Holdings>(_FakeHoldings());
    when(repo.fetchHoldings).thenAnswer((_) async => fetched);
    expect(await GetHoldings(repo)(const NoParams()), same(fetched));
  });

  test('GetSchemeDetails asks for exactly that scheme in that folio', () async {
    final fetched = Fetched<SchemeDetails>(_FakeScheme());
    when(() => repo.fetchScheme(schemeCode: 'S104', folioNumber: '2034567891'))
        .thenAnswer((_) async => fetched);

    final result = await GetSchemeDetails(repo)(
      const SchemeDetailsParams(schemeCode: 'S104', folioNumber: '2034567891'),
    );

    expect(result, same(fetched));
  });
}
