import '../../../core/constants/app_strings.dart';
import '../../../core/enums/api_enums.dart';
import 'holding.dart';

/// POR-05: how the holdings list is ordered.
enum HoldingSort {
  /// Highest current value first.
  value(AppStrings.sortByValue),

  /// Highest absolute return % first.
  returns(AppStrings.sortByReturns),

  /// Scheme name A–Z.
  name(AppStrings.sortByName);

  const HoldingSort(this.label);
  final String label;
}

/// POR-05: the user's sort and category filter. Applied on the device to the
/// list the API returned; this only reorders and hides rows, it never changes
/// a number.
class HoldingsView {
  const HoldingsView({this.sort = HoldingSort.value, this.category});

  static const initial = HoldingsView();

  final HoldingSort sort;

  /// Null shows every category.
  final AssetCategory? category;

  bool get isFiltered => category != null;

  HoldingsView copyWith({HoldingSort? sort, AssetCategory? Function()? category}) =>
      HoldingsView(
        sort: sort ?? this.sort,
        category: category == null ? this.category : category(),
      );

  /// The rows to show, in display order. Ties keep the API order.
  List<Holding> apply(List<Holding> holdings) {
    // List.sort is not stable, so the API index breaks ties.
    final rows = [
      for (var i = 0; i < holdings.length; i++)
        if (category == null || holdings[i].category == category)
          (i, holdings[i]),
    ];
    rows.sort((x, y) {
      final (a, b) = (x.$2, y.$2);
      final primary = switch (sort) {
        HoldingSort.value => b.currentValue.compareTo(a.currentValue),
        HoldingSort.returns =>
          b.absoluteReturnPercent.compareTo(a.absoluteReturnPercent),
        HoldingSort.name => a.schemeName.toLowerCase().compareTo(
          b.schemeName.toLowerCase(),
        ),
      };
      return primary != 0 ? primary : x.$1.compareTo(y.$1);
    });
    return [for (final (_, h) in rows) h];
  }

  /// The categories present in [holdings], in enum order, for filter chips.
  static List<AssetCategory> categoriesIn(List<Holding> holdings) {
    final present = {for (final h in holdings) h.category};
    return [
      for (final c in AssetCategory.values)
        if (present.contains(c)) c,
    ];
  }
}
