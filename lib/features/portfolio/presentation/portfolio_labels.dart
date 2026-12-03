import '../../../core/constants/app_strings.dart';
import '../../../core/presentation/enum_labels.dart';
import '../domain/entities/holdings_view.dart';
import '../domain/entities/portfolio_summary.dart';

/// POR-05: the sort options as the toolbar names them.
extension HoldingSortLabel on HoldingSort {
  String get label => switch (this) {
    HoldingSort.value => AppStrings.sortByValue,
    HoldingSort.returns => AppStrings.sortByReturns,
    HoldingSort.name => AppStrings.sortByName,
  };
}

/// HOM-07: the API's label for a slice, or its category's own.
extension AllocationSliceLabel on AllocationSlice {
  String get displayLabel => label ?? category.label;
}
