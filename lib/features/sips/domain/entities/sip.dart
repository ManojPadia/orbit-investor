import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/enums.dart';

/// The investor's active SIPs (brief 5.7). The count and monthly total are
/// the API's own figures, shown as-is (never summed on the device).
class ActiveSips {
  const ActiveSips({
    required this.activeCount,
    required this.totalMonthlyAmount,
    required this.sips,
  });

  final int activeCount;
  final double totalMonthlyAmount;

  /// In API order: sorted by next instalment date (HOM-09).
  final List<Sip> sips;

  bool get isEmpty => sips.isEmpty;
}

class Sip {
  const Sip({
    required this.sipId,
    required this.schemeCode,
    required this.schemeName,
    required this.folioNumber,
    required this.amount,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.nextInstalmentDate,
    required this.instalmentsPaid,
    required this.totalInstalments,
  });

  final String sipId;
  final String schemeCode;
  final String schemeName;
  final String folioNumber;
  final double amount;

  /// COM-04: an unknown frequency is [SipFrequency.unknown].
  final SipFrequency frequency;
  final DateTime? startDate;

  /// Null for an open-ended SIP.
  final DateTime? endDate;
  final DateTime nextInstalmentDate;
  final int instalmentsPaid;
  final int? totalInstalments;

  /// HOM-11: the next instalment is today or within
  /// [AppConstants.sipDueSoonDays] calendar days. Past dates are not "due
  /// soon" (the API should already have moved them forward).
  bool isDueSoon(DateTime today) {
    final from = DateTime(today.year, today.month, today.day);
    final due = DateTime(
      nextInstalmentDate.year,
      nextInstalmentDate.month,
      nextInstalmentDate.day,
    );
    // Days between two local midnights; rounding absorbs DST shifts.
    final days = (due.difference(from).inHours / Duration.hoursPerDay).round();
    return days >= 0 && days <= AppConstants.sipDueSoonDays;
  }
}
