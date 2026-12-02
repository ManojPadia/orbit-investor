import '../../../core/enums/api_enums.dart';
import '../../../core/json/json_reader.dart';

/// `GET /portfolio/summary` (brief 5.2): the investor's totals, a performance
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

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) {
    final summary = json.obj('portfolioSummary');
    final performance = json.objOrNull('performance');
    return PortfolioSummary(
      asOnDate: json.date('asOnDate'),
      currentValue: summary.dbl('currentValue'),
      investedAmount: summary.dbl('investedAmount'),
      returns: summary.dbl('returns'),
      absoluteReturnPercent: summary.dbl('absoluteReturnPercent'),
      schemeCount: summary.intOrNull('schemeCount') ?? 0,
      folioCount: summary.intOrNull('folioCount') ?? 0,
      performance: performance == null
          ? Performance.empty
          : Performance.fromJson(performance),
      allocation: json.list('assetAllocation', AllocationSlice.fromJson),
    );
  }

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

  factory Performance.fromJson(Map<String, dynamic> json) => Performance(
    period: json.strOrNull('period') ?? '',
    points: json.list('points', PerformancePoint.fromJson),
  );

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

  factory PerformancePoint.fromJson(Map<String, dynamic> json) =>
      PerformancePoint(
        date: json.date('date'),
        investedAmount: json.dbl('investedAmount'),
        currentValue: json.dbl('currentValue'),
      );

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

  /// An unrecognised category still renders: it becomes
  /// [AssetCategory.unknown] and keeps the API's own label.
  factory AllocationSlice.fromJson(Map<String, dynamic> json) {
    final category = AssetCategory.fromApi(json.strOrNull('category'));
    final apiLabel = json.strOrNull('label')?.trim();
    return AllocationSlice(
      category: category,
      label: apiLabel == null || apiLabel.isEmpty ? category.label : apiLabel,
      currentValue: json.dbl('currentValue'),
      percentage: json.dbl('percentage'),
    );
  }

  final AssetCategory category;
  final String label;
  final double currentValue;
  final double percentage;
}
