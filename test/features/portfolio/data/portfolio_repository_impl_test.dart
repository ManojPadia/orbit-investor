import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orbit_investor/core/constants/app_constants.dart';
import 'package:orbit_investor/core/data/network/api_client.dart';
import 'package:orbit_investor/core/data/network/api_endpoints.dart';
import 'package:orbit_investor/core/data/network/mock/mock_backend.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/features/portfolio/data/datasources/portfolio_remote_data_source.dart';
import 'package:orbit_investor/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:orbit_investor/features/portfolio/domain/repositories/portfolio_repository.dart';

void main() {
  late DioAdapter adapter;
  late InMemoryCacheStore cache;
  late PortfolioRepository repo;
  late Object summaryJson;

  setUpAll(() async {
    // The real mock-server response, so the test tracks the dataset.
    final backend = MockBackend(
      loadAsset: (f) async => File('assets/mock/$f').readAsStringSync(),
    );
    final token = MockBackend.issueToken(
      'INV',
      DateTime.now().add(const Duration(hours: 1)),
    );
    final r = await backend.handle(
      method: 'GET',
      path: ApiEndpoints.portfolioSummary,
      headers: {'Authorization': 'Bearer $token'},
    );
    summaryJson = jsonDecode(jsonEncode(r.body)) as Object;
  });

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://test'));
    adapter = DioAdapter(dio: dio);
    cache = InMemoryCacheStore();
    repo = PortfolioRepositoryImpl(
      PortfolioRemoteDataSourceImpl(ApiClient(dio)),
      cache,
    );
  });

  test('parses the summary and caches the raw response', () async {
    adapter.onGet(
      ApiEndpoints.portfolioSummary,
      (s) => s.reply(200, summaryJson),
    );
    final r = await repo.fetchSummary();
    expect(r.isFromCache, isFalse);
    expect(r.data.currentValue, 510279.27);
    expect(r.data.performance.points, hasLength(13));
    expect(r.data.allocation.map((a) => a.label), ['Equity', 'Debt', 'Hybrid']);
    expect(cache.entries[CacheKeys.portfolioSummary], isNotNull);
  });

  test('a server error falls back to the cached copy', () async {
    adapter.onGet(
      ApiEndpoints.portfolioSummary,
      (s) => s.reply(200, summaryJson),
    );
    await repo.fetchSummary();
    adapter.onGet(ApiEndpoints.portfolioSummary, (s) => s.reply(500, {}));
    final r = await repo.fetchSummary();
    expect(r.isFromCache, isTrue);
    expect(r.data.currentValue, 510279.27);
  });

  test('a server error without a cache is a ServerFailure', () {
    adapter.onGet(ApiEndpoints.portfolioSummary, (s) => s.reply(503, {}));
    expect(repo.fetchSummary(), throwsA(isA<ServerFailure>()));
  });

  test('a malformed body is an InvalidResponseFailure', () {
    adapter.onGet(
      ApiEndpoints.portfolioSummary,
      (s) => s.reply(200, {'asOnDate': 5}),
    );
    expect(repo.fetchSummary(), throwsA(isA<InvalidResponseFailure>()));
  });

  group('holdings and scheme details', () {
    final holdingsJson = {
      'asOnDate': '2026-11-20',
      'summary': {
        'currentValue': 10.0,
        'investedAmount': 8.0,
        'returns': 2.0,
        'absoluteReturnPercent': 25.0,
        'schemeCount': 1,
        'folioCount': 1,
      },
      'holdings': [
        {
          'schemeCode': 'S101',
          'schemeName': 'Orbit Large Cap Fund',
          'category': 'EQUITY',
          'folioNumber': '1023456789',
          'investedAmount': 8.0,
          'currentValue': 10.0,
          'returns': 2.0,
          'absoluteReturnPercent': 25.0,
        },
      ],
    };

    test('holdings are parsed and cached', () async {
      adapter.onGet(ApiEndpoints.holdings, (s) => s.reply(200, holdingsJson));
      final r = await repo.fetchHoldings();
      expect(r.data.holdings.single.schemeCode, 'S101');
      expect(cache.entries[CacheKeys.holdings], isNotNull);
    });

    test('holdings fall back to the cache when offline-ish', () async {
      adapter.onGet(ApiEndpoints.holdings, (s) => s.reply(200, holdingsJson));
      await repo.fetchHoldings();
      adapter.onGet(ApiEndpoints.holdings, (s) => s.reply(500, {}));
      final r = await repo.fetchHoldings();
      expect(r.isFromCache, isTrue);
    });

    test('SCH-01: the folio is sent as the brief\'s query parameter', () async {
      adapter.onGet(
        ApiEndpoints.scheme('S101'),
        (s) => s.reply(404, {
          'error': {'code': 'SCHEME_NOT_FOUND', 'message': 'x'},
        }),
        queryParameters: {'folio': '999'},
      );
      // SCH-04: not held in that folio.
      await expectLater(
        repo.fetchScheme(schemeCode: 'S101', folioNumber: '999'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
