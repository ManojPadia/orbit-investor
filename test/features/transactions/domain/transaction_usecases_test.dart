import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investor/core/constants/app_constants.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/domain/fetched.dart';
import 'package:orbit_investor/core/domain/usecase.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_details.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_filter.dart';
import 'package:orbit_investor/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:orbit_investor/features/transactions/domain/usecases/get_recent_transactions.dart';
import 'package:orbit_investor/features/transactions/domain/usecases/get_transaction_details.dart';
import 'package:orbit_investor/features/transactions/domain/usecases/get_transaction_page.dart';

class _MockTransactionRepository extends Mock
    implements TransactionRepository {}

class _FakeDetails extends Fake implements TransactionDetails {}

TransactionPage _page(List<TransactionSummary> items) => TransactionPage(
  items: items,
  page: 1,
  pageSize: items.length,
  totalItems: items.length,
  hasMore: false,
);

TransactionSummary _row(String id) => TransactionSummary(
  transactionId: id,
  schemeCode: 'S1',
  schemeName: 'Scheme',
  folioNumber: 'F1',
  type: TransactionType.sip,
  date: DateTime(2026, 11, 1),
  amount: 1000,
  status: TransactionStatus.success,
);

void main() {
  late _MockTransactionRepository repo;

  setUp(() {
    repo = _MockTransactionRepository();
    registerFallbackValue(TransactionFilter.none);
  });

  test('GetTransactionPage passes page, size and filter through', () async {
    const filter = TransactionFilter(type: TransactionType.sip);
    final fetched = Fetched(_page([_row('T1')]));
    when(() => repo.fetchPage(page: 2, pageSize: 10, filter: filter))
        .thenAnswer((_) async => fetched);

    final result = await GetTransactionPage(repo)(
      const TransactionPageParams(page: 2, pageSize: 10, filter: filter),
    );

    expect(result, same(fetched));
  });

  test('GetRecentTransactions asks for page 1 of the unfiltered history '
      'and keeps the offline flag (HOM-12)', () async {
    final savedAt = DateTime(2026, 12, 1);
    when(
      () => repo.fetchPage(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        filter: any(named: 'filter'),
      ),
    ).thenAnswer(
      (_) async => Fetched(_page([_row('T1'), _row('T2')]), cachedAt: savedAt),
    );

    final result = await GetRecentTransactions(repo)(const NoParams());

    verify(
      () => repo.fetchPage(
        page: 1,
        pageSize: AppConstants.homeRecentTransactionCount,
      ),
    ).called(1);
    expect(result.data.map((t) => t.transactionId), ['T1', 'T2']);
    expect(result.cachedAt, savedAt);
  });

  test('GetTransactionDetails asks for that id', () async {
    final fetched = Fetched<TransactionDetails>(_FakeDetails());
    when(() => repo.fetchDetails('TXN1')).thenAnswer((_) async => fetched);
    expect(await GetTransactionDetails(repo)('TXN1'), same(fetched));
  });
}
