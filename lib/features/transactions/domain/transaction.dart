import '../../../core/enums/api_enums.dart';
import '../../../core/json/json_reader.dart';

/// One row of `GET /transactions` (brief 5.5).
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

  factory TransactionSummary.fromJson(Map<String, dynamic> json) =>
      TransactionSummary(
        transactionId: json.str('transactionId'),
        schemeCode: json.strOrNull('schemeCode') ?? '',
        schemeName: json.str('schemeName'),
        folioNumber: json.strOrNull('folioNumber') ?? '',
        type: TransactionType.fromApi(json.strOrNull('transactionType')),
        date: json.date('transactionDate'),
        amount: json.dbl('amount'),
        status: TransactionStatus.fromApi(json.strOrNull('status')),
      );

  final String transactionId;
  final String schemeCode;
  final String schemeName;
  final String folioNumber;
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

  factory TransactionPage.fromJson(Map<String, dynamic> json) {
    final items = json.list('items', TransactionSummary.fromJson);
    return TransactionPage(
      items: items,
      page: json.integer('page'),
      pageSize: json.integer('pageSize'),
      totalItems: json.intOrNull('totalItems') ?? items.length,
      hasMore: json.boolean('hasMore', fallback: false),
    );
  }

  final List<TransactionSummary> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final bool hasMore;
}
