import 'package:json_annotation/json_annotation.dart';

import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/entities/portfolio_summary.dart';

part 'portfolio_summary_model.g.dart';

/// `GET /portfolio/summary` (brief 5.2): the investor's totals, a performance
/// series and the asset allocation. Every number is shown exactly as the API
/// returns it; nothing is recalculated on the device.
@JsonSerializable()
class PortfolioSummaryModel {
  const PortfolioSummaryModel({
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

  factory PortfolioSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$PortfolioSummaryModelFromJson(json);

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
  final PerformanceModel performance;
  @JsonKey(name: 'assetAllocation', defaultValue: <AllocationSliceModel>[])
  final List<AllocationSliceModel> allocation;

  PortfolioSummary toEntity() => PortfolioSummary(
        asOnDate: asOnDate,
        currentValue: currentValue,
        investedAmount: investedAmount,
        returns: returns,
        absoluteReturnPercent: absoluteReturnPercent,
        schemeCount: schemeCount,
        folioCount: folioCount,
        performance: performance.toEntity(),
        allocation: [for (final e in allocation) e.toEntity()],
      );

  /// A missing `portfolioSummary` reads as missing fields, so required ones
  /// still fail parsing.
  static Object? _readFromSummary(Map<dynamic, dynamic> json, String key) =>
      switch (json['portfolioSummary']) {
        final Map<dynamic, dynamic> summary => summary[key],
        _ => null,
      };

  static PerformanceModel _performance(Map<String, dynamic>? json) =>
      json == null ? PerformanceModel.empty : PerformanceModel.fromJson(json);
}

/// Portfolio value over time (HOM-03).
@JsonSerializable()
class PerformanceModel {
  const PerformanceModel({required this.period, required this.points});

  factory PerformanceModel.fromJson(Map<String, dynamic> json) =>
      _$PerformanceModelFromJson(json);

  static const empty = PerformanceModel(period: '', points: []);

  /// The API's label for the range, e.g. `1Y`.
  @JsonKey(defaultValue: '')
  final String period;
  @JsonKey(defaultValue: <PerformancePointModel>[])
  final List<PerformancePointModel> points;

  Performance toEntity() => Performance(
        period: period,
        points: [for (final e in points) e.toEntity()],
      );
}

@JsonSerializable()
class PerformancePointModel {
  const PerformancePointModel({
    required this.date,
    required this.investedAmount,
    required this.currentValue,
  });

  factory PerformancePointModel.fromJson(Map<String, dynamic> json) =>
      _$PerformancePointModelFromJson(json);

  final DateTime date;
  final double investedAmount;
  final double currentValue;

  PerformancePoint toEntity() => PerformancePoint(
        date: date,
        investedAmount: investedAmount,
        currentValue: currentValue,
      );
}

/// One category of the asset allocation (HOM-07).
@JsonSerializable()
class AllocationSliceModel {
  const AllocationSliceModel({
    required this.category,
    required this.label,
    required this.currentValue,
    required this.percentage,
  });

  factory AllocationSliceModel.fromJson(Map<String, dynamic> json) =>
      _$AllocationSliceModelFromJson(json);

  /// An unrecognised category still renders as [AssetCategory.unknown].
  @JsonKey(fromJson: parseAssetCategory)
  final AssetCategory category;

  /// The API's label, trimmed; null when it sends none.
  @JsonKey(readValue: _readLabel)
  final String? label;
  final double currentValue;
  final double percentage;

  AllocationSlice toEntity() => AllocationSlice(
        category: category,
        label: label,
        currentValue: currentValue,
        percentage: percentage,
      );

  static Object? _readLabel(Map<dynamic, dynamic> json, String key) {
    final label = json[key];
    return label is String && label.trim().isNotEmpty ? label.trim() : null;
  }
}
