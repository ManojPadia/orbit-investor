import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/holding.dart';

Holding _holding(String scheme, String folio) => Holding(
  schemeCode: scheme,
  schemeName: scheme,
  category: AssetCategory.equity,
  subCategory: '',
  folioNumber: folio,
  units: null,
  currentNav: null,
  navDate: null,
  investedAmount: 0,
  currentValue: 0,
  returns: 0,
  absoluteReturnPercent: 0,
  hasActiveSip: false,
);

void main() {
  final holdings = Holdings(
    asOnDate: DateTime(2026, 12, 1),
    totals: const PortfolioTotals(
      currentValue: 0,
      investedAmount: 0,
      returns: 0,
      absoluteReturnPercent: 0,
      schemeCount: 2,
      folioCount: 2,
    ),
    holdings: [
      _holding('S1', 'F1'),
      _holding('S2', 'F2'),
      _holding('S2', 'F3'),
    ],
  );

  test('folioFor returns the first folio holding the scheme', () {
    expect(holdings.folioFor('S2'), 'F2');
  });

  test('folioFor is null when no folio holds it (SCH-04)', () {
    expect(holdings.folioFor('S9'), isNull);
  });
}
