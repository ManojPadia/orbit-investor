/// API enum values and their display labels (brief COM-04).
///
/// Every enum has an `unknown` case: a value the app does not recognise is
/// parsed to `unknown` (shown as "Other") instead of crashing.
library;

T _parse<T extends Enum>(List<T> values, String? raw, T unknown,
    String Function(T) apiValue) {
  if (raw == null) return unknown;
  final normalised = raw.trim().toUpperCase();
  for (final v in values) {
    if (apiValue(v) == normalised) return v;
  }
  return unknown;
}

const _other = 'Other';

enum TransactionType {
  purchase('PURCHASE', 'Purchase'),
  sip('SIP', 'SIP'),
  redemption('REDEMPTION', 'Redemption'),
  switchIn('SWITCH_IN', 'Switch In'),
  switchOut('SWITCH_OUT', 'Switch Out'),
  unknown('', _other);

  const TransactionType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static TransactionType fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum TransactionStatus {
  success('SUCCESS', 'Successful'),
  pending('PENDING', 'Pending'),
  failed('FAILED', 'Failed'),
  unknown('', _other);

  const TransactionStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static TransactionStatus fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum AssetCategory {
  equity('EQUITY', 'Equity'),
  debt('DEBT', 'Debt'),
  hybrid('HYBRID', 'Hybrid'),
  unknown('', _other);

  const AssetCategory(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static AssetCategory fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum RiskLevel {
  low('LOW', 'Low'),
  lowToModerate('LOW_TO_MODERATE', 'Low to Moderate'),
  moderate('MODERATE', 'Moderate'),
  moderatelyHigh('MODERATELY_HIGH', 'Moderately High'),
  high('HIGH', 'High'),
  veryHigh('VERY_HIGH', 'Very High'),
  unknown('', _other);

  const RiskLevel(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static RiskLevel fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum SipFrequency {
  daily('DAILY', 'Daily'),
  weekly('WEEKLY', 'Weekly'),
  monthly('MONTHLY', 'Monthly'),
  quarterly('QUARTERLY', 'Quarterly'),
  unknown('', _other);

  const SipFrequency(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SipFrequency fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum PaymentMode {
  mandate('MANDATE', 'Mandate (Auto-debit)'),
  netBanking('NET_BANKING', 'Net Banking'),
  upi('UPI', 'UPI'),
  bankTransfer('BANK_TRANSFER', 'Bank Transfer'),
  switchMode('SWITCH', 'Switch'),
  unknown('', _other);

  const PaymentMode(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static PaymentMode fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum SchemePlan {
  direct('DIRECT', 'Direct'),
  regular('REGULAR', 'Regular'),
  unknown('', _other);

  const SchemePlan(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SchemePlan fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum SchemeOption {
  growth('GROWTH', 'Growth'),
  idcw('IDCW', 'IDCW'),
  unknown('', _other);

  const SchemeOption(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SchemeOption fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}
