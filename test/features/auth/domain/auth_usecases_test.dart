import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/domain/usecase.dart';
import 'package:orbit_investor/features/auth/domain/repositories/auth_repository.dart';
import 'package:orbit_investor/features/auth/domain/repositories/session_repository.dart';
import 'package:orbit_investor/features/auth/domain/usecases/end_session.dart';
import 'package:orbit_investor/features/auth/domain/usecases/login.dart';
import 'package:orbit_investor/features/auth/domain/usecases/restore_session.dart';
import 'package:orbit_investor/features/auth/domain/usecases/start_session.dart';

import '../../../helpers/test_overrides.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  group('Login', () {
    late _MockAuthRepository repo;
    late Login login;

    setUp(() {
      repo = _MockAuthRepository();
      login = Login(repo);
    });

    test('trims the username before asking the repository', () async {
      final session = demoSession();
      when(() => repo.login(username: 'demo.investor', password: 'Demo@1234'))
          .thenAnswer((_) async => session);

      final result = await login(
        const LoginParams(username: '  demo.investor ', password: 'Demo@1234'),
      );

      expect(result, same(session));
    });

    test('input that breaks the rules never reaches the repository', () async {
      await expectLater(
        login(const LoginParams(username: 'ab', password: 'short')),
        throwsA(isA<InvalidCredentialsFailure>()),
      );
      verifyZeroInteractions(repo);
    });

    test('repository failures pass through unchanged', () async {
      when(
        () => repo.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const NoInternetFailure());

      await expectLater(
        login(
          const LoginParams(username: 'demo.investor', password: 'Demo@1234'),
        ),
        throwsA(isA<NoInternetFailure>()),
      );
    });
  });

  group('session use cases delegate to the session repository', () {
    late _MockSessionRepository repo;

    setUp(() {
      repo = _MockSessionRepository();
      registerFallbackValue(demoSession());
    });

    test('StartSession', () async {
      when(() => repo.start(any())).thenAnswer((_) async {});
      final session = demoSession();
      await StartSession(repo)(session);
      verify(() => repo.start(session)).called(1);
    });

    test('EndSession', () async {
      when(repo.end).thenAnswer((_) async {});
      await EndSession(repo)(const NoParams());
      verify(repo.end).called(1);
    });

    test('RestoreSession', () async {
      final session = demoSession();
      when(repo.restore).thenAnswer((_) async => session);
      expect(await RestoreSession(repo)(const NoParams()), same(session));
    });
  });
}
