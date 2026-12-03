import '../../../../core/domain/enums.dart';

/// The investor's holdings (brief 5.3): the totals and one row per
/// scheme + folio. Every number is shown exactly as the API returns it
/// (POR-01); nothing is summed on the device.
class Holdings {
  const Holdings({
    required this.asOnDate,
    required this.totals,
    required this.holdings,
  });

  final DateTime asOnDate;
  final PortfolioTotals totals;

  /// In API order.
  final List<Holding> holdings;

  bool get isEmpty => holdings.isEmpty;

  /// The first folio holding [schemeCode], or null when none does (SCH-04).
  String? folioFor(String schemeCode) {
    for (final h in holdings) {
      if (h.schemeCode == schemeCode) return h.folioNumber;
    }
    return null;
  }
}

/// The investor's totals (POR-01).
class PortfolioTotals {
  const PortfolioTotals({
    required this.currentValue,
    required this.investedAmount,
    required this.returns,
    required this.absoluteReturnPercent,
    required this.schemeCount,
    required this.folioCount,
  });

  final double currentValue;
  final double investedAmount;
  final double returns;
  final double absoluteReturnPercent;
  final int schemeCount;
  final int folioCount;
}

/// One scheme held in one folio (POR-02).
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

  final String schemeCode;
  final String schemeName;

  /// COM-04: an unknown category becomes [AssetCategory.unknown] ("Other").
  final AssetCategory category;
  final String subCategory;
  final String folioNumber;
  final double? units;
  final double? currentNav;
  final DateTime? navDate;
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double absoluteReturnPercent;
  final bool hasActiveSip;
}
