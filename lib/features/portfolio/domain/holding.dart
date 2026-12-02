import 'package:json_annotation/json_annotation.dart';

import '../../../core/enums/api_enums.dart';

part 'holding.g.dart';

/// `GET /portfolio/holdings` (brief 5.3): the totals and one row per
/// scheme + folio. Every number is shown exactly as the API returns it
/// (POR-01); nothing is summed on the device.
@JsonSerializable()
class Holdings {
  const Holdings({
    required this.asOnDate,
    required this.totals,
    required this.holdings,
  });

  factory Holdings.fromJson(Map<String, dynamic> json) =>
      _$HoldingsFromJson(json);

  final DateTime asOnDate;
  @JsonKey(name: 'summary')
  final PortfolioTotals totals;

  /// In API order.
  @JsonKey(defaultValue: <Holding>[])
  final List<Holding> holdings;

  bool get isEmpty => holdings.isEmpty;
}

/// The investor's totals (POR-01).
@JsonSerializable()
class PortfolioTotals {
  const PortfolioTotals({
    required this.currentValue,
    required this.investedAmount,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.schemeCount,
    required this.folioCount,
  });

  factory PortfolioTotals.fromJson(Map<String, dynamic> json) =>
      _$PortfolioTotalsFromJson(json);

  final double currentValue;
  final double investedAmount;
  final double returns;
  final double absoluteReturnPercent;
  @JsonKey(defaultValue: 0)
  final int schemeCount;
  @JsonKey(defaultValue: 0)
  final int folioCount;
}

/// One scheme held in one folio (POR-02).
@JsonSerializable()
class Holding {
  const Holding({
    required this.schemeCode,
    required this.schemeName,
    required this.category,
    required this.subCategory,
    required this.folioNumber,
    required this.units,
    required this.currentNav,
    required this.navDate,
    required this.investedAmount,
    required this.currentValue,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.hasActiveSip,
  });

  factory Holding.fromJson(Map<String, dynamic> json) =>
      _$HoldingFromJson(json);

  final String schemeCode;
  final String schemeName;

  /// COM-04: an unknown category becomes [AssetCategory.unknown] ("Other").
  @JsonKey(fromJson: AssetCategory.fromApi)
  final AssetCategory category;
  @JsonKey(defaultValue: '')
  final String subCategory;
  final String folioNumber;
  final double? units;
  final double? currentNav;
  final DateTime? navDate;
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double absoluteReturnPercent;
  @JsonKey(defaultValue: false)
  final bool hasActiveSip;
}
