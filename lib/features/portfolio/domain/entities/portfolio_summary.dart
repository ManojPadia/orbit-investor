import '../../../../core/domain/enums.dart';

/// The portfolio summary (brief 5.2): the investor's totals, a performance
/// series and the asset allocation. Every number is shown exactly as the API
/// returns it; nothing is recalculated on the device.
class PortfolioSummary {
  const PortfolioSummary({
    required this.asOnDate,
    required this.currentValue,
    required this.investedAmount,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.schemeCount,
    required this.folioCount,
    required this.performance,
    required this.allocation,
  });

  final DateTime asOnDate;

  final double currentValue;
  final double investedAmount;
  final double returns;
  final double absoluteReturnPercent;
  final int schemeCount;
  final int folioCount;
  final Performance performance;
  final List<AllocationSlice> allocation;
}

/// Portfolio value over time (HOM-03).
class Performance {
  const Performance({required this.period, required this.points});

  static const empty = Performance(period: '', points: []);

  /// The API's label for the range, e.g. `1Y`.
  final String period;
  final List<PerformancePoint> points;

  /// A line needs at least two points to mean anything.
  bool get canChart => points.length >= 2;
}

class PerformancePoint {
  const PerformancePoint({
    required this.date,
    required this.investedAmount,
    required this.currentValue,
  });

  final DateTime date;
  final double investedAmount;
  final double currentValue;
}

/// One category of the asset allocation (HOM-07).
class AllocationSlice {
  const AllocationSlice({
    required this.category,
    required this.label,
    required this.currentValue,
    required this.percentage,
  });

  /// An unrecognised category is [AssetCategory.unknown].
  final AssetCategory category;

  /// The API's own label for the slice; null when it sent none (the
  /// category's label is shown instead).
  final String? label;
  final double currentValue;
  final double percentage;
}
