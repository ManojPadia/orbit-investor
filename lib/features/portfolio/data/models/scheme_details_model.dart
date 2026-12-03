import 'package:json_annotation/json_annotation.dart';

import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/entities/scheme_details.dart';

part 'scheme_details_model.g.dart';

/// `GET /schemes/{schemeCode}?folio={folio}` (brief 5.4): one scheme as held
/// in one folio. Values are shown as received (SCH-02).
@JsonSerializable()
class SchemeDetailsModel {
  const SchemeDetailsModel({
    required this.schemeCode,
    required this.schemeName,
    required this.category,
    required this.subCategory,
    required this.plan,
    required this.option,
    required this.riskLevel,
    required this.holding,
    required this.fundInfo,
    this.activeSip,
    this.navHistory = const [],
  });

  factory SchemeDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$SchemeDetailsModelFromJson(json);

  final String schemeCode;
  final String schemeName;
  @JsonKey(fromJson: parseAssetCategory)
  final AssetCategory category;
  @JsonKey(defaultValue: '')
  final String subCategory;
  @JsonKey(fromJson: parseSchemePlan)
  final SchemePlan plan;
  @JsonKey(fromJson: parseSchemeOption)
  final SchemeOption option;
  @JsonKey(fromJson: parseRiskLevel)
  final RiskLevel riskLevel;
  final SchemeHoldingModel holding;
  final FundInfoModel fundInfo;

  /// SCH-03: null when the folio has no active SIP; the card is then hidden.
  final ActiveSipModel? activeSip;

  /// Oldest first. Optional: the chart is hidden with fewer than two points.
  final List<NavPointModel> navHistory;

  SchemeDetails toEntity() => SchemeDetails(
        schemeCode: schemeCode,
        schemeName: schemeName,
        category: category,
        subCategory: subCategory,
        plan: plan,
        option: option,
        riskLevel: riskLevel,
        holding: holding.toEntity(),
        fundInfo: fundInfo.toEntity(),
        activeSip: activeSip?.toEntity(),
        navHistory: [for (final e in navHistory) e.toEntity()],
      );
}

/// "My holding" (SCH-02).
@JsonSerializable()
class SchemeHoldingModel {
  const SchemeHoldingModel({
    required this.folioNumber,
    required this.units,
    required this.averageNav,
    required this.currentNav,
    required this.navDate,
    required this.investedAmount,
    required this.currentValue,
    required this.returns,
    required this.absoluteReturnPercent,
  });

  factory SchemeHoldingModel.fromJson(Map<String, dynamic> json) =>
      _$SchemeHoldingModelFromJson(json);

  final String folioNumber;
  final double units;
  final double? averageNav;
  final double currentNav;
  final DateTime? navDate;
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double absoluteReturnPercent;

  SchemeHolding toEntity() => SchemeHolding(
        folioNumber: folioNumber,
        units: units,
        averageNav: averageNav,
        currentNav: currentNav,
        navDate: navDate,
        investedAmount: investedAmount,
        currentValue: currentValue,
        returns: returns,
        absoluteReturnPercent: absoluteReturnPercent,
      );
}

/// Fund facts (SCH-02). Every field is optional: a missing one hides its row.
@JsonSerializable()
class FundInfoModel {
  const FundInfoModel({
    this.benchmark,
    this.fundManager,
    this.expenseRatioPercent,
    this.exitLoad,
    this.minSipAmount,
    this.minLumpsumAmount,
  });

  factory FundInfoModel.fromJson(Map<String, dynamic> json) =>
      _$FundInfoModelFromJson(json);

  final String? benchmark;
  final String? fundManager;
  final double? expenseRatioPercent;
  final String? exitLoad;
  final double? minSipAmount;
  final double? minLumpsumAmount;

  FundInfo toEntity() => FundInfo(
        benchmark: benchmark,
        fundManager: fundManager,
        expenseRatioPercent: expenseRatioPercent,
        exitLoad: exitLoad,
        minSipAmount: minSipAmount,
        minLumpsumAmount: minLumpsumAmount,
      );
}

/// The folio's active SIP in this scheme (SCH-03).
@JsonSerializable()
class ActiveSipModel {
  const ActiveSipModel({
    required this.sipId,
    required this.amount,
    required this.frequency,
    required this.nextInstalmentDate,
  });

  factory ActiveSipModel.fromJson(Map<String, dynamic> json) =>
      _$ActiveSipModelFromJson(json);

  final String sipId;
  final double amount;
  @JsonKey(fromJson: parseSipFrequency)
  final SipFrequency frequency;
  final DateTime nextInstalmentDate;

  ActiveSip toEntity() => ActiveSip(
        sipId: sipId,
        amount: amount,
        frequency: frequency,
        nextInstalmentDate: nextInstalmentDate,
      );
}

@JsonSerializable()
class NavPointModel {
  const NavPointModel({required this.date, required this.nav});

  factory NavPointModel.fromJson(Map<String, dynamic> json) =>
      _$NavPointModelFromJson(json);

  final DateTime date;
  final double nav;

  NavPoint toEntity() => NavPoint(
        date: date,
        nav: nav,
      );
}
