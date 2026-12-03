import '../../../../core/domain/enums.dart';

/// One row of the transaction history (brief 5.5).
class TransactionSummary {
  const TransactionSummary({
    required this.transactionId,
    required this.schemeCode,
    required this.schemeName,
    required this.folioNumber,
    required this.type,
    required this.date,
    required this.amount,
    required this.status,
  });

  final String transactionId;
  final String schemeCode;
  final String schemeName;
  final String folioNumber;

  /// COM-04: unknown values become `unknown` ("Other"), never an error.
  final TransactionType type;
  final DateTime date;
  final double amount;
  final TransactionStatus status;
}

/// A page of transactions, newest first.
class TransactionPage {
  const TransactionPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  final List<TransactionSummary> items;
  final int page;
  final int pageSize;

  /// Without a total the page reports the number of items it holds.
  final int totalItems;
  final bool hasMore;
}
