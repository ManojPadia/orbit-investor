import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orbit_investor/core/constants/app_constants.dart';
import 'package:orbit_investor/core/data/network/api_client.dart';
import 'package:orbit_investor/core/data/network/api_endpoints.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/features/transactions/data/datasources/transaction_remote_data_source.dart';
import 'package:orbit_investor/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_filter.dart';
import 'package:orbit_investor/features/transactions/domain/repositories/transaction_repository.dart';

void main() {
  late DioAdapter adapter;
  late InMemoryCacheStore cache;
  late TransactionRepository repo;

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://test'));
    adapter = DioAdapter(dio: dio);
    cache = InMemoryCacheStore();
    repo = TransactionRepositoryImpl(
      TransactionRemoteDataSourceImpl(ApiClient(dio)),
      cache,
    );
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

  test('timeout without a cache is a TimeoutFailure', () {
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
      throwsA(isA<TimeoutFailure>()),
    );
  });

  test(
    'TXN-05: filters go to the server and get their own cache entry',
    () async {
      adapter.onGet(
        ApiEndpoints.transactions,
        (s) => s.reply(200, {
          'items': <Object>[],
          'page': 1,
          'pageSize': 10,
          'totalItems': 0,
          'hasMore': false,
        }),
        queryParameters: {
          'page': 1,
          'pageSize': 10,
          'type': 'SIP',
          'status': 'FAILED',
        },
      );
      final r = await repo.fetchPage(
        page: 1,
        pageSize: 10,
        filter: const TransactionFilter(
          type: TransactionType.sip,
          status: TransactionStatus.failed,
        ),
      );
      expect(r.data.items, isEmpty);
      expect(cache.entries.keys, [
        CacheKeys.transactionsPage(1, 10, type: 'SIP', status: 'FAILED'),
      ]);
      expect(
        CacheKeys.transactionsPage(1, 10, type: 'SIP', status: 'FAILED'),
        isNot(CacheKeys.transactionsPage(1, 10)),
      );
    },
  );

  test('TXD-01: fetches details by id and caches them', () async {
    adapter.onGet(
      ApiEndpoints.transaction('TXN26111604'),
      (s) => s.reply(200, {
        'transactionId': 'TXN26111604',
        'schemeName': 'Orbit Large Cap Fund - Direct Plan - Growth',
        'category': 'EQUITY',
        'transactionType': 'SIP',
        'transactionDate': '2026-11-16',
        'status': 'SUCCESS',
        'amount': 5000.0,
        'netAmount': 4999.75,
      }),
    );
    final r = await repo.fetchDetails('TXN26111604');
    expect(r.data.netAmount, 4999.75);
    expect(cache.entries.keys, [CacheKeys.transactionDetails('TXN26111604')]);
  });

  test('TXD-05: 404 is a NotFoundFailure, even with a cached copy', () async {
    await cache.write(CacheKeys.transactionDetails('GONE'), {
      'transactionId': 'GONE',
    });
    adapter.onGet(
      ApiEndpoints.transaction('GONE'),
      (s) => s.reply(404, {
        'error': {'code': 'TRANSACTION_NOT_FOUND', 'message': 'No such id.'},
      }),
    );
    await expectLater(
      repo.fetchDetails('GONE'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
