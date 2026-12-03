import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_filter.dart';

void main() {
  test('chips offer every known value and never "Other"', () {
    expect(TransactionFilter.typeOptions, [
      TransactionType.purchase,
      TransactionType.sip,
      TransactionType.redemption,
      TransactionType.switchIn,
      TransactionType.switchOut,
    ]);
    expect(TransactionFilter.statusOptions, [
      TransactionStatus.success,
      TransactionStatus.pending,
      TransactionStatus.failed,
    ]);
  });

  test('each setter changes only its own half', () {
    const filter = TransactionFilter(type: TransactionType.sip);
    final both = filter.withStatus(TransactionStatus.failed);
    expect(both.type, TransactionType.sip);
    expect(both.status, TransactionStatus.failed);
    expect(both.withType(null).status, TransactionStatus.failed);
    expect(both.isActive, isTrue);
    expect(TransactionFilter.none.isActive, isFalse);
  });

  test('value equality, so an unchanged filter does not reload', () {
    expect(
      const TransactionFilter(type: TransactionType.sip),
      TransactionFilter.none.withType(TransactionType.sip),
    );
    expect(TransactionFilter.none.hashCode, const TransactionFilter().hashCode);
  });
}
