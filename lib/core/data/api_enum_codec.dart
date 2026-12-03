/// API wire codes for the shared domain enums (brief COM-04).
///
/// Parsing is tolerant of case and surrounding whitespace, and any value the
/// app does not recognise (or a missing one) becomes `unknown` instead of
/// throwing.
library;
import '../domain/enums.dart';

/// Two-way mapping between one enum and its API codes.
final class EnumCodec<T extends Enum> {
  const EnumCodec(this._codes, this.unknown);

  final Map<T, String> _codes;
  final T unknown;

  /// The API code for [value]; `unknown` has none.
  String encode(T value) => _codes[value] ?? '';

  T decode(String? raw) {
    if (raw == null) return unknown;
    final normalised = raw.trim().toUpperCase();
    // An empty value must never match `unknown`'s (absent) code.
    if (normalised.isEmpty) return unknown;
    for (final entry in _codes.entries) {
      if (entry.value == normalised) return entry.key;
    }
    return unknown;
  }
}

const transactionTypeCodec = EnumCodec<TransactionType>({
  TransactionType.purchase: 'PURCHASE',
  TransactionType.sip: 'SIP',
  TransactionType.redemption: 'REDEMPTION',
  TransactionType.switchIn: 'SWITCH_IN',
  TransactionType.switchOut: 'SWITCH_OUT',
}, TransactionType.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
TransactionType parseTransactionType(String? raw) =>
    transactionTypeCodec.decode(raw);

extension TransactionTypeApi on TransactionType {
  String get apiValue => transactionTypeCodec.encode(this);
}

const transactionStatusCodec = EnumCodec<TransactionStatus>({
  TransactionStatus.success: 'SUCCESS',
  TransactionStatus.pending: 'PENDING',
  TransactionStatus.failed: 'FAILED',
}, TransactionStatus.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
TransactionStatus parseTransactionStatus(String? raw) =>
    transactionStatusCodec.decode(raw);

extension TransactionStatusApi on TransactionStatus {
  String get apiValue => transactionStatusCodec.encode(this);
}

const assetCategoryCodec = EnumCodec<AssetCategory>({
  AssetCategory.equity: 'EQUITY',
  AssetCategory.debt: 'DEBT',
  AssetCategory.hybrid: 'HYBRID',
}, AssetCategory.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
AssetCategory parseAssetCategory(String? raw) => assetCategoryCodec.decode(raw);

extension AssetCategoryApi on AssetCategory {
  String get apiValue => assetCategoryCodec.encode(this);
}

const riskLevelCodec = EnumCodec<RiskLevel>({
  RiskLevel.low: 'LOW',
  RiskLevel.lowToModerate: 'LOW_TO_MODERATE',
  RiskLevel.moderate: 'MODERATE',
  RiskLevel.moderatelyHigh: 'MODERATELY_HIGH',
  RiskLevel.high: 'HIGH',
  RiskLevel.veryHigh: 'VERY_HIGH',
}, RiskLevel.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
RiskLevel parseRiskLevel(String? raw) => riskLevelCodec.decode(raw);

extension RiskLevelApi on RiskLevel {
  String get apiValue => riskLevelCodec.encode(this);
}

const sipFrequencyCodec = EnumCodec<SipFrequency>({
  SipFrequency.daily: 'DAILY',
  SipFrequency.weekly: 'WEEKLY',
  SipFrequency.monthly: 'MONTHLY',
  SipFrequency.quarterly: 'QUARTERLY',
}, SipFrequency.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
SipFrequency parseSipFrequency(String? raw) => sipFrequencyCodec.decode(raw);

extension SipFrequencyApi on SipFrequency {
  String get apiValue => sipFrequencyCodec.encode(this);
}

const paymentModeCodec = EnumCodec<PaymentMode>({
  PaymentMode.mandate: 'MANDATE',
  PaymentMode.netBanking: 'NET_BANKING',
  PaymentMode.upi: 'UPI',
  PaymentMode.bankTransfer: 'BANK_TRANSFER',
  PaymentMode.switchMode: 'SWITCH',
}, PaymentMode.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
PaymentMode parsePaymentMode(String? raw) => paymentModeCodec.decode(raw);

extension PaymentModeApi on PaymentMode {
  String get apiValue => paymentModeCodec.encode(this);
}

const schemePlanCodec = EnumCodec<SchemePlan>({
  SchemePlan.direct: 'DIRECT',
  SchemePlan.regular: 'REGULAR',
}, SchemePlan.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
SchemePlan parseSchemePlan(String? raw) => schemePlanCodec.decode(raw);

extension SchemePlanApi on SchemePlan {
  String get apiValue => schemePlanCodec.encode(this);
}

const schemeOptionCodec = EnumCodec<SchemeOption>({
  SchemeOption.growth: 'GROWTH',
  SchemeOption.idcw: 'IDCW',
}, SchemeOption.unknown);

/// For `@JsonKey(fromJson: …)`, which needs a top-level function.
SchemeOption parseSchemeOption(String? raw) => schemeOptionCodec.decode(raw);

extension SchemeOptionApi on SchemeOption {
  String get apiValue => schemeOptionCodec.encode(this);
}
