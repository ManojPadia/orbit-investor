import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/holdings_view.dart';

import '../../../helpers/home_fakes.dart';

void main() {
  final rows = [
    sampleHolding(code: 'A', name: 'beta', current: 100, returnPercent: 5),
    sampleHolding(
      code: 'B',
      name: 'Alpha',
      current: 300,
      returnPercent: 1,
      category: AssetCategory.debt,
    ),
    sampleHolding(code: 'C', name: 'gamma', current: 200, returnPercent: 9),
    sampleHolding(code: 'D', name: 'delta', current: 200, returnPercent: 9),
  ];
  List<String> codes(HoldingsView v) =>
      v.apply(rows).map((h) => h.schemeCode).toList();

  group('POR-05 sort', () {
    test('by value: highest first, ties keep API order', () {
      expect(codes(HoldingsView.initial), ['B', 'C', 'D', 'A']);
    });

    test('by returns %: highest first, ties keep API order', () {
      expect(
        codes(const HoldingsView(sort: HoldingSort.returns)),
        ['C', 'D', 'A', 'B'],
      );
    });

    test('by name: A–Z ignoring case', () {
      expect(
        codes(const HoldingsView(sort: HoldingSort.name)),
        ['B', 'A', 'D', 'C'],
      );
    });
  });

  group('POR-05 filter', () {
    test('keeps only the chosen category', () {
      expect(
        codes(const HoldingsView(category: AssetCategory.debt)),
        ['B'],
      );
    });

    test('a category with no holdings shows nothing', () {
      expect(
        codes(const HoldingsView(category: AssetCategory.hybrid)),
        isEmpty,
      );
    });

    test('copyWith can clear the filter', () {
      const filtered = HoldingsView(category: AssetCategory.debt);
      expect(filtered.isFiltered, isTrue);
      expect(filtered.copyWith(category: () => null).isFiltered, isFalse);
      expect(filtered.copyWith(sort: HoldingSort.name).category,
          AssetCategory.debt);
    });

    test('categoriesIn lists present categories in enum order', () {
      expect(HoldingsView.categoriesIn(rows), [
        AssetCategory.equity,
        AssetCategory.debt,
      ]);
    });
  });

  test('never changes the list it was given', () {
    final before = rows.map((h) => h.schemeCode).toList();
    const HoldingsView(sort: HoldingSort.name).apply(rows);
    expect(rows.map((h) => h.schemeCode), before);
  });
}
