/// API enum values and their display labels (brief COM-04).
///
/// Every enum has an `unknown` case: a value the app does not recognise is
/// parsed to `unknown` (shown as "Other") instead of crashing.
library;

import '../constants/app_strings.dart';

T _parse<T extends Enum>(List<T> values, String? raw, T unknown,
    String Function(T) apiValue) {
  if (raw == null) return unknown;
  final normalised = raw.trim().toUpperCase();
  for (final v in values) {
    if (apiValue(v) == normalised) return v;
  }
  return unknown;
}


enum TransactionType {
  purchase('PURCHASE', AppStrings.txnPurchase),
  sip('SIP', AppStrings.txnSip),
  redemption('REDEMPTION', AppStrings.txnRedemption),
  switchIn('SWITCH_IN', AppStrings.txnSwitchIn),
  switchOut('SWITCH_OUT', AppStrings.txnSwitchOut),
  unknown('', AppStrings.other);

  const TransactionType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static TransactionType fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum TransactionStatus {
  success('SUCCESS', AppStrings.statusSuccess),
  pending('PENDING', AppStrings.statusPending),
  failed('FAILED', AppStrings.statusFailed),
  unknown('', AppStrings.other);

  const TransactionStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static TransactionStatus fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum AssetCategory {
  equity('EQUITY', AppStrings.categoryEquity),
  debt('DEBT', AppStrings.categoryDebt),
  hybrid('HYBRID', AppStrings.categoryHybrid),
  unknown('', AppStrings.other);

  const AssetCategory(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static AssetCategory fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum RiskLevel {
  low('LOW', AppStrings.riskLow),
  lowToModerate('LOW_TO_MODERATE', AppStrings.riskLowToModerate),
  moderate('MODERATE', AppStrings.riskModerate),
  moderatelyHigh('MODERATELY_HIGH', AppStrings.riskModeratelyHigh),
  high('HIGH', AppStrings.riskHigh),
  veryHigh('VERY_HIGH', AppStrings.riskVeryHigh),
  unknown('', AppStrings.other);

  const RiskLevel(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static RiskLevel fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum SipFrequency {
  daily('DAILY', AppStrings.freqDaily),
  weekly('WEEKLY', AppStrings.freqWeekly),
  monthly('MONTHLY', AppStrings.freqMonthly),
  quarterly('QUARTERLY', AppStrings.freqQuarterly),
  unknown('', AppStrings.other);

  const SipFrequency(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SipFrequency fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum PaymentMode {
  mandate('MANDATE', AppStrings.payMandate),
  netBanking('NET_BANKING', AppStrings.payNetBanking),
  upi('UPI', AppStrings.payUpi),
  bankTransfer('BANK_TRANSFER', AppStrings.payBankTransfer),
  switchMode('SWITCH', AppStrings.paySwitch),
  unknown('', AppStrings.other);

  const PaymentMode(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static PaymentMode fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum SchemePlan {
  direct('DIRECT', AppStrings.planDirect),
  regular('REGULAR', AppStrings.planRegular),
  unknown('', AppStrings.other);

  const SchemePlan(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SchemePlan fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}

enum SchemeOption {
  growth('GROWTH', AppStrings.optionGrowth),
  idcw('IDCW', AppStrings.optionIdcw),
  unknown('', AppStrings.other);

  const SchemeOption(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SchemeOption fromApi(String? raw) =>
      _parse(values, raw, unknown, (v) => v.apiValue);
}
