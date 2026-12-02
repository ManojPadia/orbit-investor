import 'package:json_annotation/json_annotation.dart';

import '../../../core/enums/api_enums.dart';

part 'transaction_details.g.dart';

/// `GET /transactions/{id}` (brief 5.6).
///
/// Everything the API may leave out is nullable: PENDING and FAILED
/// transactions have no NAV, NAV date or units, non-SIP transactions have no
/// SIP ID or instalment number, and only FAILED ones carry a failure reason.
/// Amounts are kept exactly as received (TXD-04): nothing here derives one
/// money value from another.
@JsonSerializable()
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

  factory TransactionDetails.fromJson(Map<String, dynamic> json) =>
      _$TransactionDetailsFromJson(json);

  final String transactionId;
  final String? schemeCode;
  final String schemeName;
  @JsonKey(fromJson: AssetCategory.fromApi)
  final AssetCategory category;

  /// COM-04: an unknown category keeps the API's own wording.
  @JsonKey(readValue: _readCategoryLabel)
  final String categoryLabel;
  @JsonKey(defaultValue: '')
  final String folioNumber;
  @JsonKey(name: 'transactionType', fromJson: TransactionType.fromApi)
  final TransactionType type;
  @JsonKey(fromJson: _nonBlank)
  final String? sipId;
  final int? instalmentNumber;
  @JsonKey(name: 'transactionDate')
  final DateTime date;
  @JsonKey(fromJson: TransactionStatus.fromApi)
  final TransactionStatus status;
  @JsonKey(fromJson: _nonBlank)
  final String? statusMessage;
  final double amount;
  final double? nav;
  final DateTime? navDate;
  final double? units;
  final TransactionCharges? charges;
  final double? netAmount;

  /// Null when the API sends none; an unrecognised one is `unknown`.
  @JsonKey(fromJson: _paymentMode)
  final PaymentMode? paymentMode;
  @JsonKey(fromJson: _nonBlank)
  final String? bankName;
  @JsonKey(fromJson: _nonBlank)
  final String? maskedAccountNumber;
  @JsonKey(fromJson: _nonBlank)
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

  static PaymentMode? _paymentMode(String? raw) =>
      raw == null ? null : PaymentMode.fromApi(raw);

  static Object? _readCategoryLabel(Map<dynamic, dynamic> json, String _) {
    final raw = json['category'];
    final category = AssetCategory.fromApi(raw is String ? raw : null);
    if (category != AssetCategory.unknown) return category.label;
    return _nonBlank(raw is String ? raw : null) ?? category.label;
  }
}

/// The charges breakdown, exactly as the API sent it (TXD-04). Every field is
/// optional so a missing one hides its row instead of showing a made-up zero.
@JsonSerializable()
class TransactionCharges {
  const TransactionCharges({
    this.stampDuty,
    this.stt,
    this.exitLoad,
    this.totalCharges,
  });

  factory TransactionCharges.fromJson(Map<String, dynamic> json) =>
      _$TransactionChargesFromJson(json);

  final double? stampDuty;
  final double? stt;
  final double? exitLoad;
  final double? totalCharges;
}

/// One step of `statusHistory`, oldest first (TXD-06).
@JsonSerializable()
class StatusEvent {
  const StatusEvent({required this.label, required this.timestamp});

  factory StatusEvent.fromJson(Map<String, dynamic> json) =>
      _$StatusEventFromJson(json);

  final String label;
  final DateTime timestamp;
}
