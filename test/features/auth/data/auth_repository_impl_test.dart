import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/network/api_client.dart';
import 'package:orbit_investor/core/data/network/mock/mock_backend.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:orbit_investor/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:orbit_investor/features/auth/domain/repositories/auth_repository.dart';

import '../../../helpers/scripted_adapter.dart';

void main() {
  late ScriptedAdapter adapter;
  late AuthRepository repo;

  setUp(() {
    adapter = ScriptedAdapter(mockBackendReplies());
    repo = AuthRepositoryImpl(
      AuthRemoteDataSourceImpl(ApiClient(scriptedDio(adapter))),
    );
  });

  Future<void> login({String password = MockBackend.demoPassword}) =>
      repo.login(username: MockBackend.demoUsername, password: password);

  test('LGN-05: demo credentials return a session', () async {
    final session = await repo.login(
      username: MockBackend.demoUsername,
      password: MockBackend.demoPassword,
    );
    expect(session.token, startsWith('mock.'));
    expect(session.investor.name, 'Demo Investor');
    expect(session.expiresAt.isAfter(DateTime.now()), isTrue);
  });

  test('wrong password → InvalidCredentialsFailure, not a generic 401', () {
    expect(
      login(password: 'Wrong@1234'),
      throwsA(isA<InvalidCredentialsFailure>()),
    );
  });

  test('the credentials are sent only in the request body', () async {
    late Uri url;
    late Object? data;
    final real = adapter.handler;
    adapter.handler = (request) {
      url = request.uri;
      data = request.data;
      return real(request);
    };
    await login();
    expect(url.query, isEmpty);
    expect(data, {
      'username': MockBackend.demoUsername,
      'password': MockBackend.demoPassword,
    });
  });

  final expected = {
    WireFailure.offline: isA<NoInternetFailure>(),
    WireFailure.timeout: isA<TimeoutFailure>(),
    WireFailure.serverError: isA<ServerFailure>(),
    WireFailure.serviceUnavailable: isA<ServerFailure>(),
    WireFailure.notFound: isA<NotFoundFailure>(),
    WireFailure.unauthorized: isA<UnauthorizedFailure>(),
    WireFailure.wrongShape: isA<InvalidResponseFailure>(),
    WireFailure.notJson: isA<InvalidResponseFailure>(),
  };
  for (final MapEntry(key: failure, value: matcher) in expected.entries) {
    test('${failure.name} → ${matcher.runtimeType}', () {
      adapter.handler = failure.reply;
      expect(login(), throwsA(matcher));
    });
  }

  test('a 200 without a token is an invalid response', () {
    adapter.handler = (_) async => jsonReply(200, {'investor': {}});
    expect(login(), throwsA(isA<InvalidResponseFailure>()));
  });
}
