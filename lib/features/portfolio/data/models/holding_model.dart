import 'package:json_annotation/json_annotation.dart';

import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/entities/holding.dart';

part 'holding_model.g.dart';

/// `GET /portfolio/holdings` (brief 5.3): the totals and one row per
/// scheme + folio. Every number is shown exactly as the API returns it
/// (POR-01); nothing is summed on the device.
@JsonSerializable()
class HoldingsModel {
  const HoldingsModel({
    required this.asOnDate,
    required this.totals,
    required this.holdings,
  });

  factory HoldingsModel.fromJson(Map<String, dynamic> json) =>
      _$HoldingsModelFromJson(json);

  final DateTime asOnDate;
  @JsonKey(name: 'summary')
  final PortfolioTotalsModel totals;

  /// In API order.
  @JsonKey(defaultValue: <HoldingModel>[])
  final List<HoldingModel> holdings;

  Holdings toEntity() => Holdings(
        asOnDate: asOnDate,
        totals: totals.toEntity(),
        holdings: [for (final e in holdings) e.toEntity()],
      );
}

/// The investor's totals (POR-01).
@JsonSerializable()
class PortfolioTotalsModel {
  const PortfolioTotalsModel({
    required this.currentValue,
    required this.investedAmount,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.schemeCount,
    required this.folioCount,
  });

  factory PortfolioTotalsModel.fromJson(Map<String, dynamic> json) =>
      _$PortfolioTotalsModelFromJson(json);

  final double currentValue;
  final double investedAmount;
  final double returns;
  final double absoluteReturnPercent;
  @JsonKey(defaultValue: 0)
  final int schemeCount;
  @JsonKey(defaultValue: 0)
  final int folioCount;

  PortfolioTotals toEntity() => PortfolioTotals(
        currentValue: currentValue,
        investedAmount: investedAmount,
        returns: returns,
        absoluteReturnPercent: absoluteReturnPercent,
        schemeCount: schemeCount,
        folioCount: folioCount,
      );
}

/// One scheme held in one folio (POR-02).
@JsonSerializable()
class HoldingModel {
  const HoldingModel({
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

  factory HoldingModel.fromJson(Map<String, dynamic> json) =>
      _$HoldingModelFromJson(json);

  final String schemeCode;
  final String schemeName;

  /// COM-04: an unknown category becomes [AssetCategory.unknown] ("Other").
  @JsonKey(fromJson: parseAssetCategory)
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

  Holding toEntity() => Holding(
        schemeCode: schemeCode,
        schemeName: schemeName,
        category: category,
        subCategory: subCategory,
        folioNumber: folioNumber,
        units: units,
        currentNav: currentNav,
        navDate: navDate,
        investedAmount: investedAmount,
        currentValue: currentValue,
        returns: returns,
        absoluteReturnPercent: absoluteReturnPercent,
        hasActiveSip: hasActiveSip,
      );
}
