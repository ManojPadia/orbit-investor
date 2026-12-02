import 'package:json_annotation/json_annotation.dart';

import '../../../core/enums/api_enums.dart';

part 'transaction.g.dart';

/// One row of `GET /transactions` (brief 5.5).
@JsonSerializable()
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
      _$TransactionSummaryFromJson(json);

  final String transactionId;
  @JsonKey(defaultValue: '')
  final String schemeCode;
  final String schemeName;
  @JsonKey(defaultValue: '')
  final String folioNumber;

  /// COM-04: unknown values become `unknown` ("Other"), never an error.
  @JsonKey(name: 'transactionType', fromJson: TransactionType.fromApi)
  final TransactionType type;
  @JsonKey(name: 'transactionDate')
  final DateTime date;
  final double amount;
  @JsonKey(fromJson: TransactionStatus.fromApi)
  final TransactionStatus status;
}

/// A page of transactions, newest first.
@JsonSerializable()
class TransactionPage {
  const TransactionPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  factory TransactionPage.fromJson(Map<String, dynamic> json) =>
      _$TransactionPageFromJson(json);

  @JsonKey(defaultValue: <TransactionSummary>[])
  final List<TransactionSummary> items;
  final int page;
  final int pageSize;

  /// Without a total the page reports the number of items it holds.
  @JsonKey(readValue: _readTotalItems)
  final int totalItems;
  @JsonKey(defaultValue: false)
  final bool hasMore;

  static Object? _readTotalItems(Map<dynamic, dynamic> json, String key) =>
      json[key] ??
      switch (json['items']) {
        final List<dynamic> items => items.length,
        _ => 0,
      };
}
