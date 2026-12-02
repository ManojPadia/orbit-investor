import 'package:json_annotation/json_annotation.dart';

import '../../../core/enums/api_enums.dart';

part 'scheme_details.g.dart';

/// `GET /schemes/{schemeCode}?folio={folio}` (brief 5.4): one scheme as held
/// in one folio. Values are shown as received (SCH-02).
@JsonSerializable()
class SchemeDetails {
  const SchemeDetails({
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

  factory SchemeDetails.fromJson(Map<String, dynamic> json) =>
      _$SchemeDetailsFromJson(json);

  final String schemeCode;
  final String schemeName;
  @JsonKey(fromJson: AssetCategory.fromApi)
  final AssetCategory category;
  @JsonKey(defaultValue: '')
  final String subCategory;
  @JsonKey(fromJson: SchemePlan.fromApi)
  final SchemePlan plan;
  @JsonKey(fromJson: SchemeOption.fromApi)
  final SchemeOption option;
  @JsonKey(fromJson: RiskLevel.fromApi)
  final RiskLevel riskLevel;
  final SchemeHolding holding;
  final FundInfo fundInfo;

  /// SCH-03: null when the folio has no active SIP; the card is then hidden.
  final ActiveSip? activeSip;

  /// Oldest first. Optional: the chart is hidden with fewer than two points.
  final List<NavPoint> navHistory;

  bool get canChartNav => navHistory.length >= 2;
}

/// "My holding" (SCH-02).
@JsonSerializable()
class SchemeHolding {
  const SchemeHolding({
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

  factory SchemeHolding.fromJson(Map<String, dynamic> json) =>
      _$SchemeHoldingFromJson(json);

  final String folioNumber;
  final double units;
  final double? averageNav;
  final double currentNav;
  final DateTime? navDate;
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double absoluteReturnPercent;
}

/// Fund facts (SCH-02). Every field is optional: a missing one hides its row.
@JsonSerializable()
class FundInfo {
  const FundInfo({
    this.benchmark,
    this.fundManager,
    this.expenseRatioPercent,
    this.exitLoad,
    this.minSipAmount,
    this.minLumpsumAmount,
  });

  factory FundInfo.fromJson(Map<String, dynamic> json) =>
      _$FundInfoFromJson(json);

  final String? benchmark;
  final String? fundManager;
  final double? expenseRatioPercent;
  final String? exitLoad;
  final double? minSipAmount;
  final double? minLumpsumAmount;
}

/// The folio's active SIP in this scheme (SCH-03).
@JsonSerializable()
class ActiveSip {
  const ActiveSip({
    required this.sipId,
    required this.amount,
    required this.frequency,
    required this.nextInstalmentDate,
  });

  factory ActiveSip.fromJson(Map<String, dynamic> json) =>
      _$ActiveSipFromJson(json);

  final String sipId;
  final double amount;
  @JsonKey(fromJson: SipFrequency.fromApi)
  final SipFrequency frequency;
  final DateTime nextInstalmentDate;
}

@JsonSerializable()
class NavPoint {
  const NavPoint({required this.date, required this.nav});

  factory NavPoint.fromJson(Map<String, dynamic> json) =>
      _$NavPointFromJson(json);

  final DateTime date;
  final double nav;
}
