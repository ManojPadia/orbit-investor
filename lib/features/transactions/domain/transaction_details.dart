import '../../../core/enums/api_enums.dart';
import '../../../core/json/json_reader.dart';

/// `GET /transactions/{id}` (brief 5.6).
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
    required this.categoryLabel,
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

  factory TransactionDetails.fromJson(Map<String, dynamic> json) {
    final rawCategory = json.strOrNull('category');
    final category = AssetCategory.fromApi(rawCategory);
    final rawPaymentMode = json.strOrNull('paymentMode');
    return TransactionDetails(
      transactionId: json.str('transactionId'),
      schemeCode: json.strOrNull('schemeCode'),
      schemeName: json.str('schemeName'),
      category: category,
      // COM-04: an unknown category keeps the API's own wording.
      categoryLabel: category == AssetCategory.unknown
          ? _nonBlank(rawCategory) ?? category.label
          : category.label,
      folioNumber: json.strOrNull('folioNumber') ?? '',
      type: TransactionType.fromApi(json.strOrNull('transactionType')),
      sipId: _nonBlank(json.strOrNull('sipId')),
      instalmentNumber: json.intOrNull('instalmentNumber'),
      date: json.date('transactionDate'),
      status: TransactionStatus.fromApi(json.strOrNull('status')),
      statusMessage: _nonBlank(json.strOrNull('statusMessage')),
      amount: json.dbl('amount'),
      nav: json.dblOrNull('nav'),
      navDate: json.dateOrNull('navDate'),
      units: json.dblOrNull('units'),
      charges: switch (json.objOrNull('charges')) {
        final Map<String, dynamic> c => TransactionCharges.fromJson(c),
        null => null,
      },
      netAmount: json.dblOrNull('netAmount'),
      paymentMode: rawPaymentMode == null
          ? null
          : PaymentMode.fromApi(rawPaymentMode),
      bankName: _nonBlank(json.strOrNull('bankName')),
      maskedAccountNumber: _nonBlank(json.strOrNull('maskedAccountNumber')),
      failureReason: _nonBlank(json.strOrNull('failureReason')),
      statusHistory: json.list('statusHistory', StatusEvent.fromJson),
    );
  }

  final String transactionId;
  final String? schemeCode;
  final String schemeName;
  final AssetCategory category;
  final String categoryLabel;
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

  static String? _nonBlank(String? value) =>
      value == null || value.trim().isEmpty ? null : value;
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

  factory TransactionCharges.fromJson(Map<String, dynamic> json) =>
      TransactionCharges(
        stampDuty: json.dblOrNull('stampDuty'),
        stt: json.dblOrNull('stt'),
        exitLoad: json.dblOrNull('exitLoad'),
        totalCharges: json.dblOrNull('totalCharges'),
      );

  final double? stampDuty;
  final double? stt;
  final double? exitLoad;
  final double? totalCharges;
}

/// One step of `statusHistory`, oldest first (TXD-06).
class StatusEvent {
  const StatusEvent({required this.label, required this.timestamp});

  factory StatusEvent.fromJson(Map<String, dynamic> json) =>
      StatusEvent(label: json.str('label'), timestamp: json.date('timestamp'));

  final String label;
  final DateTime timestamp;
}
