import 'package:json_annotation/json_annotation.dart';

import '../../../core/enums/api_enums.dart';

part 'portfolio_summary.g.dart';

/// `GET /portfolio/summary` (brief 5.2): the investor's totals, a performance
/// series and the asset allocation. Every number is shown exactly as the API
/// returns it; nothing is recalculated on the device.
@JsonSerializable()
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

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) =>
      _$PortfolioSummaryFromJson(json);

  final DateTime asOnDate;

  // The totals sit in a nested `portfolioSummary` object.
  @JsonKey(readValue: _readFromSummary)
  final double currentValue;
  @JsonKey(readValue: _readFromSummary)
  final double investedAmount;
  @JsonKey(readValue: _readFromSummary)
  final double returns;
  @JsonKey(readValue: _readFromSummary)
  final double absoluteReturnPercent;
  @JsonKey(readValue: _readFromSummary, defaultValue: 0)
  final int schemeCount;
  @JsonKey(readValue: _readFromSummary, defaultValue: 0)
  final int folioCount;
  @JsonKey(fromJson: _performance)
  final Performance performance;
  @JsonKey(name: 'assetAllocation', defaultValue: <AllocationSlice>[])
  final List<AllocationSlice> allocation;

  /// A missing `portfolioSummary` reads as missing fields, so required ones
  /// still fail parsing.
  static Object? _readFromSummary(Map<dynamic, dynamic> json, String key) =>
      switch (json['portfolioSummary']) {
        final Map<dynamic, dynamic> summary => summary[key],
        _ => null,
      };

  static Performance _performance(Map<String, dynamic>? json) =>
      json == null ? Performance.empty : Performance.fromJson(json);
}

/// Portfolio value over time (HOM-03).
@JsonSerializable()
class Performance {
  const Performance({required this.period, required this.points});

  factory Performance.fromJson(Map<String, dynamic> json) =>
      _$PerformanceFromJson(json);

  static const empty = Performance(period: '', points: []);

  /// The API's label for the range, e.g. `1Y`.
  @JsonKey(defaultValue: '')
  final String period;
  @JsonKey(defaultValue: <PerformancePoint>[])
  final List<PerformancePoint> points;

  /// A line needs at least two points to mean anything.
  bool get canChart => points.length >= 2;
}

@JsonSerializable()
class PerformancePoint {
  const PerformancePoint({
    required this.date,
    required this.investedAmount,
    required this.currentValue,
  });

  factory PerformancePoint.fromJson(Map<String, dynamic> json) =>
      _$PerformancePointFromJson(json);

  final DateTime date;
  final double investedAmount;
  final double currentValue;
}

/// One category of the asset allocation (HOM-07).
@JsonSerializable()
class AllocationSlice {
  const AllocationSlice({
    required this.category,
    required this.label,
    required this.currentValue,
    required this.percentage,
  });

  factory AllocationSlice.fromJson(Map<String, dynamic> json) =>
      _$AllocationSliceFromJson(json);

  /// An unrecognised category still renders as [AssetCategory.unknown].
  @JsonKey(fromJson: AssetCategory.fromApi)
  final AssetCategory category;

  /// The API's label, or the category's own when the API sends none.
  @JsonKey(readValue: _readLabel)
  final String label;
  final double currentValue;
  final double percentage;

  static Object? _readLabel(Map<dynamic, dynamic> json, String key) {
    final label = json[key];
    if (label is String && label.trim().isNotEmpty) return label.trim();
    final category = json['category'];
    return AssetCategory.fromApi(category is String ? category : null).label;
  }
}
