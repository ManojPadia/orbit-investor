import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/transactions/data/models/transaction_model.dart';

void main() {
  test('parses a page envelope and its rows', () {
    final page = TransactionPageModel.fromJson({
      'items': [
        {
          'transactionId': 'TXN1',
          'schemeCode': 'S101',
          'schemeName': 'Orbit Large Cap Fund',
          'folioNumber': '1023456789',
          'transactionType': 'SIP',
          'transactionDate': '2026-11-15',
          'amount': 5000.0,
          'status': 'FAILED',
        },
        {
          'transactionId': 'TXN2',
          'schemeName': 'Orbit Gold Fund',
          'transactionType': 'BONUS',
          'transactionDate': '2026-11-14',
          'amount': 1,
          'status': 'REVERSED',
        },
      ],
      'page': 1,
      'pageSize': 5,
      'totalItems': 23,
      'hasMore': true,
    }).toEntity();
    expect(page.items, hasLength(2));
    expect(page.items[0].type, TransactionType.sip);
    expect(page.items[0].status, TransactionStatus.failed);
    expect(page.items[0].date, DateTime(2026, 11, 15));
    // Unknown enum values become "Other", never a crash.
    expect(page.items[1].type, TransactionType.unknown);
    expect(page.items[1].status, TransactionStatus.unknown);
    expect(page.totalItems, 23);
    expect(page.hasMore, isTrue);
  });

  test('a row without an id is rejected', () {
    expect(
      () => TransactionSummaryModel.fromJson({'schemeName': 'x'}).toEntity(),
      throwsA(isA<CheckedFromJsonException>()),
    );
  });
}
