import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orbit_investor/core/constants/app_constants.dart';
import 'package:orbit_investor/core/network/api_client.dart';
import 'package:orbit_investor/core/network/api_endpoints.dart';
import 'package:orbit_investor/core/network/api_exception.dart';
import 'package:orbit_investor/core/storage/cache_store.dart';
import 'package:orbit_investor/features/transactions/data/transaction_repository.dart';

void main() {
  late DioAdapter adapter;
  late InMemoryCacheStore cache;
  late TransactionRepository repo;

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://test'));
    adapter = DioAdapter(dio: dio);
    cache = InMemoryCacheStore();
    repo = ApiTransactionRepository(ApiClient(dio), cache);
  });

  test('sends page and pageSize and caches each page separately', () async {
    adapter.onGet(
      ApiEndpoints.transactions,
      (s) => s.reply(200, {
        'items': [
          {
            'transactionId': 'TXN1',
            'schemeName': 'Orbit Large Cap Fund',
            'transactionType': 'SIP',
            'transactionDate': '2026-11-15',
            'amount': 5000,
            'status': 'SUCCESS',
          },
        ],
        'page': 1,
        'pageSize': 5,
        'totalItems': 23,
        'hasMore': true,
      }),
      queryParameters: {'page': 1, 'pageSize': 5},
    );
    final r = await repo.fetchPage(page: 1, pageSize: 5);
    expect(r.data.items.single.transactionId, 'TXN1');
    expect(r.data.hasMore, isTrue);
    expect(cache.entries.keys, [CacheKeys.transactionsPage(1, 5)]);
  });

  test('timeout without a cache is a TimeoutException', () {
    adapter.onGet(
      ApiEndpoints.transactions,
      (s) => s.throws(
        0,
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.transactions),
          type: DioExceptionType.receiveTimeout,
        ),
      ),
      queryParameters: {'page': 1, 'pageSize': 5},
    );
    expect(
      repo.fetchPage(page: 1, pageSize: 5),
      throwsA(isA<TimeoutException>()),
    );
  });
}
