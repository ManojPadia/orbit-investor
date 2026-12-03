/// Display labels for the shared domain enums. Unknown values read "Other".
library;
import '../constants/app_strings.dart';
import '../domain/enums.dart';

extension TransactionTypeLabel on TransactionType {
  String get label => switch (this) {
    TransactionType.purchase => AppStrings.txnPurchase,
    TransactionType.sip => AppStrings.txnSip,
    TransactionType.redemption => AppStrings.txnRedemption,
    TransactionType.switchIn => AppStrings.txnSwitchIn,
    TransactionType.switchOut => AppStrings.txnSwitchOut,
    TransactionType.unknown => AppStrings.other,
  };
}

extension TransactionStatusLabel on TransactionStatus {
  String get label => switch (this) {
    TransactionStatus.success => AppStrings.statusSuccess,
    TransactionStatus.pending => AppStrings.statusPending,
    TransactionStatus.failed => AppStrings.statusFailed,
    TransactionStatus.unknown => AppStrings.other,
  };
}

extension AssetCategoryLabel on AssetCategory {
  String get label => switch (this) {
    AssetCategory.equity => AppStrings.categoryEquity,
    AssetCategory.debt => AppStrings.categoryDebt,
    AssetCategory.hybrid => AppStrings.categoryHybrid,
    AssetCategory.unknown => AppStrings.other,
  };
}

extension RiskLevelLabel on RiskLevel {
  String get label => switch (this) {
    RiskLevel.low => AppStrings.riskLow,
    RiskLevel.lowToModerate => AppStrings.riskLowToModerate,
    RiskLevel.moderate => AppStrings.riskModerate,
    RiskLevel.moderatelyHigh => AppStrings.riskModeratelyHigh,
    RiskLevel.high => AppStrings.riskHigh,
    RiskLevel.veryHigh => AppStrings.riskVeryHigh,
    RiskLevel.unknown => AppStrings.other,
  };
}

extension SipFrequencyLabel on SipFrequency {
  String get label => switch (this) {
    SipFrequency.daily => AppStrings.freqDaily,
    SipFrequency.weekly => AppStrings.freqWeekly,
    SipFrequency.monthly => AppStrings.freqMonthly,
    SipFrequency.quarterly => AppStrings.freqQuarterly,
    SipFrequency.unknown => AppStrings.other,
  };
}

extension PaymentModeLabel on PaymentMode {
  String get label => switch (this) {
    PaymentMode.mandate => AppStrings.payMandate,
    PaymentMode.netBanking => AppStrings.payNetBanking,
    PaymentMode.upi => AppStrings.payUpi,
    PaymentMode.bankTransfer => AppStrings.payBankTransfer,
    PaymentMode.switchMode => AppStrings.paySwitch,
    PaymentMode.unknown => AppStrings.other,
  };
}

extension SchemePlanLabel on SchemePlan {
  String get label => switch (this) {
    SchemePlan.direct => AppStrings.planDirect,
    SchemePlan.regular => AppStrings.planRegular,
    SchemePlan.unknown => AppStrings.other,
  };
}

extension SchemeOptionLabel on SchemeOption {
  String get label => switch (this) {
    SchemeOption.growth => AppStrings.optionGrowth,
    SchemeOption.idcw => AppStrings.optionIdcw,
    SchemeOption.unknown => AppStrings.other,
  };
}
