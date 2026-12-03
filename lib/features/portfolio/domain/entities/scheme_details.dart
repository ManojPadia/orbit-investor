import '../../../../core/domain/enums.dart';

/// One scheme as held in one folio (brief 5.4). Values are shown as
/// received (SCH-02).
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

  final String schemeCode;
  final String schemeName;
  final AssetCategory category;
  final String subCategory;
  final SchemePlan plan;
  final SchemeOption option;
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
class FundInfo {
  const FundInfo({
    this.benchmark,
    this.fundManager,
    this.expenseRatioPercent,
    this.exitLoad,
    this.minSipAmount,
    this.minLumpsumAmount,
  });

  final String? benchmark;
  final String? fundManager;
  final double? expenseRatioPercent;
  final String? exitLoad;
  final double? minSipAmount;
  final double? minLumpsumAmount;
}

/// The folio's active SIP in this scheme (SCH-03).
class ActiveSip {
  const ActiveSip({
    required this.sipId,
    required this.amount,
    required this.frequency,
    required this.nextInstalmentDate,
  });

  final String sipId;
  final double amount;
  final SipFrequency frequency;
  final DateTime nextInstalmentDate;
}

class NavPoint {
  const NavPoint({required this.date, required this.nav});

  final DateTime date;
  final double nav;
}
