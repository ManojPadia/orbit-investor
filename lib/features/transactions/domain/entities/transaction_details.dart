import '../../../../core/domain/enums.dart';

/// One transaction in full (brief 5.6).
///
/// Everything the API may leave out is nullable: PENDING and FAILED
/// transactions have no NAV, NAV date or units, non-SIP transactions have no
/// SIP ID or instalment number, and only FAILED ones carry a failure reason.
/// Amounts are kept exactly as received (TXD-04): nothing here derives one
/// money value from another.
class TransactionDetails {
  const TransactionDetails({
    required this.transactionId,
    required this.schemeName,
    required this.category,
    this.categoryName,
    required this.folioNumber,
    required this.type,
    required this.date,
    required this.status,
    required this.amount,
    this.schemeCode,
    this.statusMessage,
    this.sipId,
    this.instalmentNumber,
    this.nav,
    this.navDate,
    this.units,
    this.charges,
    this.netAmount,
    this.paymentMode,
    this.bankName,
    this.maskedAccountNumber,
    this.failureReason,
    this.statusHistory = const [],
  });

  final String transactionId;
  final String? schemeCode;
  final String schemeName;
  final AssetCategory category;

  /// COM-04: the API's own category text when [category] is not one the app
  /// knows (so it can still be shown); null otherwise.
  final String? categoryName;
  final String folioNumber;
  final TransactionType type;
  final String? sipId;
  final int? instalmentNumber;
  final DateTime date;
  final TransactionStatus status;
  final String? statusMessage;
  final double amount;
  final double? nav;
  final DateTime? navDate;
  final double? units;
  final TransactionCharges? charges;
  final double? netAmount;

  /// Null when the API sends none; an unrecognised one is `unknown`.
  final PaymentMode? paymentMode;
  final String? bankName;
  final String? maskedAccountNumber;
  final String? failureReason;
  final List<StatusEvent> statusHistory;

  /// TXD-03: a PENDING transaction has no NAV, NAV date or units yet; the
  /// screen shows "Awaiting allotment" in their place.
  bool get isAwaitingAllotment =>
      status == TransactionStatus.pending && units == null;

  /// Whether any allotment value (NAV, NAV date, units) was returned.
  bool get hasAllotment => nav != null || navDate != null || units != null;

  /// TXD-03: FAILED transactions show their reason in an error box.
  bool get showsFailure =>
      status == TransactionStatus.failed && failureReason != null;

  /// SIP ID and instalment number exist only for SIP transactions.
  bool get hasSipInfo => sipId != null || instalmentNumber != null;
}

/// The charges breakdown, exactly as the API sent it (TXD-04). Every field is
/// optional so a missing one hides its row instead of showing a made-up zero.
class TransactionCharges {
  const TransactionCharges({
    this.stampDuty,
    this.stt,
    this.exitLoad,
    this.totalCharges,
  });

  final double? stampDuty;
  final double? stt;
  final double? exitLoad;
  final double? totalCharges;
}

/// One step of `statusHistory`, oldest first (TXD-06).
class StatusEvent {
  const StatusEvent({required this.label, required this.timestamp});

  final String label;
  final DateTime timestamp;
}
