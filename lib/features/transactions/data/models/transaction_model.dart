import 'package:json_annotation/json_annotation.dart';

import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/entities/transaction.dart';

part 'transaction_model.g.dart';

/// One row of `GET /transactions` (brief 5.5).
@JsonSerializable()
class TransactionSummaryModel {
  const TransactionSummaryModel({
    required this.transactionId,
    required this.schemeCode,
    required this.schemeName,
    required this.folioNumber,
    required this.type,
    required this.date,
    required this.amount,
    required this.status,
  });

  factory TransactionSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionSummaryModelFromJson(json);

  final String transactionId;
  @JsonKey(defaultValue: '')
  final String schemeCode;
  final String schemeName;
  @JsonKey(defaultValue: '')
  final String folioNumber;

  /// COM-04: unknown values become `unknown` ("Other"), never an error.
  @JsonKey(name: 'transactionType', fromJson: parseTransactionType)
  final TransactionType type;
  @JsonKey(name: 'transactionDate')
  final DateTime date;
  final double amount;
  @JsonKey(fromJson: parseTransactionStatus)
  final TransactionStatus status;

  TransactionSummary toEntity() => TransactionSummary(
        transactionId: transactionId,
        schemeCode: schemeCode,
        schemeName: schemeName,
        folioNumber: folioNumber,
        type: type,
        date: date,
        amount: amount,
        status: status,
      );
}

/// A page of transactions, newest first.
@JsonSerializable()
class TransactionPageModel {
  const TransactionPageModel({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  factory TransactionPageModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionPageModelFromJson(json);

  @JsonKey(defaultValue: <TransactionSummaryModel>[])
  final List<TransactionSummaryModel> items;
  final int page;
  final int pageSize;

  /// Without a total the page reports the number of items it holds.
  @JsonKey(readValue: _readTotalItems)
  final int totalItems;
  @JsonKey(defaultValue: false)
  final bool hasMore;

  TransactionPage toEntity() => TransactionPage(
        items: [for (final e in items) e.toEntity()],
        page: page,
        pageSize: pageSize,
        totalItems: totalItems,
        hasMore: hasMore,
      );

  static Object? _readTotalItems(Map<dynamic, dynamic> json, String key) =>
      json[key] ??
      switch (json['items']) {
        final List<dynamic> items => items.length,
        _ => 0,
      };
}
