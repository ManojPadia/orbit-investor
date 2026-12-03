import 'package:json_annotation/json_annotation.dart';

import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/entities/transaction_details.dart';

part 'transaction_details_model.g.dart';

/// `GET /transactions/{id}` (brief 5.6).
///
/// Everything the API may leave out is nullable: PENDING and FAILED
/// transactions have no NAV, NAV date or units, non-SIP transactions have no
/// SIP ID or instalment number, and only FAILED ones carry a failure reason.
/// Amounts are kept exactly as received (TXD-04): nothing here derives one
/// money value from another.
@JsonSerializable()
class TransactionDetailsModel {
  const TransactionDetailsModel({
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

  factory TransactionDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionDetailsModelFromJson(json);

  final String transactionId;
  final String? schemeCode;
  final String schemeName;
  @JsonKey(fromJson: parseAssetCategory)
  final AssetCategory category;

  /// COM-04: an unknown category keeps the API's own wording.
  @JsonKey(readValue: _readCategoryName)
  final String? categoryName;
  @JsonKey(defaultValue: '')
  final String folioNumber;
  @JsonKey(name: 'transactionType', fromJson: parseTransactionType)
  final TransactionType type;
  @JsonKey(fromJson: _nonBlank)
  final String? sipId;
  final int? instalmentNumber;
  @JsonKey(name: 'transactionDate')
  final DateTime date;
  @JsonKey(fromJson: parseTransactionStatus)
  final TransactionStatus status;
  @JsonKey(fromJson: _nonBlank)
  final String? statusMessage;
  final double amount;
  final double? nav;
  final DateTime? navDate;
  final double? units;
  final TransactionChargesModel? charges;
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
  final List<StatusEventModel> statusHistory;

  TransactionDetails toEntity() => TransactionDetails(
        transactionId: transactionId,
        schemeCode: schemeCode,
        schemeName: schemeName,
        category: category,
        categoryName: categoryName,
        folioNumber: folioNumber,
        type: type,
        sipId: sipId,
        instalmentNumber: instalmentNumber,
        date: date,
        status: status,
        statusMessage: statusMessage,
        amount: amount,
        nav: nav,
        navDate: navDate,
        units: units,
        charges: charges?.toEntity(),
        netAmount: netAmount,
        paymentMode: paymentMode,
        bankName: bankName,
        maskedAccountNumber: maskedAccountNumber,
        failureReason: failureReason,
        statusHistory: [for (final e in statusHistory) e.toEntity()],
      );

  static String? _nonBlank(String? value) =>
      value == null || value.trim().isEmpty ? null : value;

  static PaymentMode? _paymentMode(String? raw) =>
      raw == null ? null : parsePaymentMode(raw);

  /// The raw category text, kept only when it is not a category the app
  /// knows.
  static Object? _readCategoryName(Map<dynamic, dynamic> json, String _) {
    final raw = json['category'];
    final text = raw is String ? raw : null;
    return parseAssetCategory(text) == AssetCategory.unknown
        ? _nonBlank(text)
        : null;
  }
}

/// The charges breakdown, exactly as the API sent it (TXD-04). Every field is
/// optional so a missing one hides its row instead of showing a made-up zero.
@JsonSerializable()
class TransactionChargesModel {
  const TransactionChargesModel({
    this.stampDuty,
    this.stt,
    this.exitLoad,
    this.totalCharges,
  });

  factory TransactionChargesModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionChargesModelFromJson(json);

  final double? stampDuty;
  final double? stt;
  final double? exitLoad;
  final double? totalCharges;

  TransactionCharges toEntity() => TransactionCharges(
        stampDuty: stampDuty,
        stt: stt,
        exitLoad: exitLoad,
        totalCharges: totalCharges,
      );
}

/// One step of `statusHistory`, oldest first (TXD-06).
@JsonSerializable()
class StatusEventModel {
  const StatusEventModel({required this.label, required this.timestamp});

  factory StatusEventModel.fromJson(Map<String, dynamic> json) =>
      _$StatusEventModelFromJson(json);

  final String label;
  final DateTime timestamp;

  StatusEvent toEntity() => StatusEvent(
        label: label,
        timestamp: timestamp,
      );
}
