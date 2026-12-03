import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/network/api_client.dart';
import 'package:orbit_investor/core/network/api_exception.dart';
import 'package:orbit_investor/core/network/mock/mock_backend.dart';
import 'package:orbit_investor/features/auth/data/auth_repository.dart';

import '../../helpers/scripted_adapter.dart';

void main() {
  late ScriptedAdapter adapter;
  late AuthRepository repo;

  setUp(() {
    adapter = ScriptedAdapter(mockBackendReplies());
    repo = ApiAuthRepository(ApiClient(scriptedDio(adapter)));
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

  test('wrong password → InvalidCredentialsException, not a generic 401', () {
    expect(
      login(password: 'Wrong@1234'),
      throwsA(isA<InvalidCredentialsException>()),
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
    WireFailure.offline: isA<NoInternetException>(),
    WireFailure.timeout: isA<TimeoutException>(),
    WireFailure.serverError: isA<ServerException>(),
    WireFailure.serviceUnavailable: isA<ServerException>(),
    WireFailure.notFound: isA<NotFoundException>(),
    WireFailure.unauthorized: isA<UnauthorizedException>(),
    WireFailure.wrongShape: isA<InvalidResponseException>(),
    WireFailure.notJson: isA<InvalidResponseException>(),
  };
  for (final MapEntry(key: failure, value: matcher) in expected.entries) {
    test('${failure.name} → ${matcher.runtimeType}', () {
      adapter.handler = failure.reply;
      expect(login(), throwsA(matcher));
    });
  }

  test('a 200 without a token is an invalid response', () {
    adapter.handler = (_) async => jsonReply(200, {'investor': {}});
    expect(login(), throwsA(isA<InvalidResponseException>()));
  });
}
