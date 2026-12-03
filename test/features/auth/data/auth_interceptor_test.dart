import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:orbit_investor/core/data/network/api_client.dart';
import 'package:orbit_investor/core/data/network/api_endpoints.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/features/auth/data/datasources/auth_interceptor.dart';

void main() {
  final now = DateTime(2026, 11, 20, 10);
  late Dio dio;
  late DioAdapter adapter;
  late int expiredCalls;
  ({String token, DateTime expiresAt})? session;

  setUp(() {
    expiredCalls = 0;
    session = (token: 'tok', expiresAt: now.add(const Duration(minutes: 5)));
    dio = Dio(BaseOptions(baseUrl: 'https://test'));
    adapter = DioAdapter(dio: dio);
    dio.interceptors.add(
      AuthInterceptor(
        readSession: () => session,
        onSessionExpired: () => expiredCalls++,
        clock: () => now,
      ),
    );
  });

  test('adds the bearer token', () async {
    adapter.onGet(
      '/sips/active',
      (s) => s.reply(200, {'ok': true}),
      headers: {'Authorization': 'Bearer tok'},
    );
    final r = await dio.get<Object>('/sips/active');
    expect(r.statusCode, 200);
  });

  test('an expired token fails locally and signs the user out', () async {
    session = (
      token: 'tok',
      expiresAt: now.subtract(const Duration(seconds: 1)),
    );
    final api = ApiClient(dio);
    await expectLater(
      api.get('/sips/active', parse: (b) => b),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(expiredCalls, 1);
  });

  test('a 401 from the server signs the user out', () async {
    adapter.onGet('/sips/active', (s) => s.reply(401, {}));
    await expectLater(
      ApiClient(dio).get('/sips/active', parse: (b) => b),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(expiredCalls, 1);
  });

  test('a 401 from login is a credentials error, not an expiry', () async {
    session = null;
    adapter.onPost(
      ApiEndpoints.login,
      (s) => s.reply(401, {
        'error': {'code': 'INVALID_CREDENTIALS'},
      }),
      data: Matchers.any,
    );
    await expectLater(
      ApiClient(dio).post(ApiEndpoints.login, data: {}, parse: (b) => b),
      throwsA(isA<InvalidCredentialsFailure>()),
    );
    expect(expiredCalls, 0);
  });
}
