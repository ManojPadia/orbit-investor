/// Shared domain enums (brief COM-04).
///
/// Plain values only. Every enum has an `unknown` case, so a value the app
/// does not recognise never crashes: the API codes live in the data layer
/// (`core/data/api_enum_codec.dart`) and the display labels in presentation
/// (`core/presentation/enum_labels.dart`).
library;

enum TransactionType { purchase, sip, redemption, switchIn, switchOut, unknown }

enum TransactionStatus { success, pending, failed, unknown }

enum AssetCategory { equity, debt, hybrid, unknown }

enum RiskLevel {
  low,
  lowToModerate,
  moderate,
  moderatelyHigh,
  high,
  veryHigh,
  unknown,
}

enum SipFrequency { daily, weekly, monthly, quarterly, unknown }

enum PaymentMode { mandate, netBanking, upi, bankTransfer, switchMode, unknown }

enum SchemePlan { direct, regular, unknown }

enum SchemeOption { growth, idcw, unknown }
