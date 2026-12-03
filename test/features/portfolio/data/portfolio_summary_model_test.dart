import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/portfolio/data/models/portfolio_summary_model.dart';
import 'package:orbit_investor/features/portfolio/presentation/portfolio_labels.dart';

Map<String, dynamic> _json({Object? allocation, Object? performance}) => {
  'asOnDate': '2026-11-20',
  'portfolioSummary': {
    'currentValue': 510273.22,
    'investedAmount': 445000.0,
    'returns': 65273.22,
    'absoluteReturnPercent': 14.67,
    'schemeCount': 4,
    'folioCount': 2,
  },
  'performance': performance,
  'assetAllocation': allocation,
};

void main() {
  test('parses the summary exactly as sent', () {
    final s = PortfolioSummaryModel.fromJson(
      _json(
        performance: {
          'period': '1Y',
          'points': [
            {
              'date': '2026-10-20',
              'investedAmount': 435000,
              'currentValue': 493599.13,
            },
            {
              'date': '2026-11-20',
              'investedAmount': 445000,
              'currentValue': 510273.22,
            },
          ],
        },
        allocation: [
          {
            'category': 'EQUITY',
            'label': 'Equity',
            'currentValue': 323468.26,
            'percentage': 63.39,
          },
        ],
      ),
    ).toEntity();
    expect(s.currentValue, 510273.22);
    expect(s.returns, 65273.22);
    expect(s.absoluteReturnPercent, 14.67);
    expect(s.asOnDate, DateTime(2026, 11, 20));
    expect(s.performance.period, '1Y');
    expect(s.performance.canChart, isTrue);
    expect(s.allocation.single.category, AssetCategory.equity);
  });

  test('an unknown category keeps the API label (HOM-07)', () {
    final s = PortfolioSummaryModel.fromJson(
      _json(
        allocation: [
          {
            'category': 'GOLD',
            'label': 'Gold',
            'currentValue': 10.0,
            'percentage': 1.0,
          },
          {'category': 'REIT', 'currentValue': 10.0, 'percentage': 1.0},
        ],
      ),
    ).toEntity();
    expect(s.allocation[0].category, AssetCategory.unknown);
    expect(s.allocation[0].displayLabel, 'Gold');
    // No label at all: falls back to "Other".
    expect(s.allocation[1].label, isNull);
    expect(s.allocation[1].displayLabel, 'Other');
  });

  test('missing allocation and performance are empty, not errors', () {
    final s = PortfolioSummaryModel.fromJson(_json()).toEntity();
    expect(s.allocation, isEmpty);
    expect(s.performance.points, isEmpty);
    expect(s.performance.canChart, isFalse);
  });

  test('a single point cannot be charted', () {
    final s = PortfolioSummaryModel.fromJson(
      _json(
        performance: {
          'points': [
            {'date': '2026-11-20', 'investedAmount': 1, 'currentValue': 1},
          ],
        },
      ),
    ).toEntity();
    expect(s.performance.canChart, isFalse);
  });

  test('a wrongly typed required field throws FormatException', () {
    final json = _json()..['portfolioSummary'] = {'currentValue': 'abc'};
    expect(
      () => PortfolioSummaryModel.fromJson(json).toEntity(),
      throwsA(isA<CheckedFromJsonException>()),
    );
  });
}
