import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orbit_investor/core/data/network/api_client.dart';
import 'package:orbit_investor/core/data/network/api_endpoints.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/features/sips/data/datasources/sip_remote_data_source.dart';
import 'package:orbit_investor/features/sips/data/repositories/sip_repository_impl.dart';
import 'package:orbit_investor/features/sips/domain/repositories/sip_repository.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late SipRepository repo;

  const body = {
    'summary': {'activeSipCount': 1, 'totalMonthlyAmount': 2000.0},
    'sips': [
      {
        'sipId': 'SIP000845',
        'schemeCode': 'S104',
        'schemeName': 'Orbit Balanced Advantage Fund',
        'amount': 2000.0,
        'frequency': 'MONTHLY',
        'nextInstalmentDate': '2026-11-25',
      },
    ],
  };

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://test'));
    adapter = DioAdapter(dio: dio);
    repo = SipRepositoryImpl(
      SipRemoteDataSourceImpl(ApiClient(dio)),
      InMemoryCacheStore(),
    );
  });

  test('parses active SIPs', () async {
    adapter.onGet(ApiEndpoints.activeSips, (s) => s.reply(200, body));
    final r = await repo.fetchActiveSips();
    expect(r.data.activeCount, 1);
    expect(r.data.totalMonthlyAmount, 2000.0);
    expect(r.data.sips.single.sipId, 'SIP000845');
  });

  test('offline serves the cached copy', () async {
    adapter.onGet(ApiEndpoints.activeSips, (s) => s.reply(200, body));
    await repo.fetchActiveSips();
    adapter.onGet(
      ApiEndpoints.activeSips,
      (s) => s.throws(
        0,
        DioException.connectionError(
          requestOptions: RequestOptions(path: ApiEndpoints.activeSips),
          reason: 'offline',
        ),
      ),
    );
    final r = await repo.fetchActiveSips();
    expect(r.isFromCache, isTrue);
    expect(r.data.sips, hasLength(1));
  });

  test('401 is not hidden by the cache', () async {
    adapter.onGet(ApiEndpoints.activeSips, (s) => s.reply(200, body));
    await repo.fetchActiveSips();
    adapter.onGet(ApiEndpoints.activeSips, (s) => s.reply(401, {}));
    expect(repo.fetchActiveSips(), throwsA(isA<UnauthorizedFailure>()));
  });
}
