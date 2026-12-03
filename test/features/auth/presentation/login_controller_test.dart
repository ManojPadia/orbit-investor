import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/presentation/failure_messages.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/features/auth/di.dart';
import 'package:orbit_investor/features/auth/domain/entities/session.dart';
import 'package:orbit_investor/features/auth/domain/repositories/auth_repository.dart';
import 'package:orbit_investor/features/auth/presentation/providers/login_controller.dart';
import 'package:orbit_investor/features/auth/presentation/providers/session_controller.dart';

import '../../../helpers/test_overrides.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late InMemorySecureStore secure;
  late ProviderContainer container;

  setUp(() {
    repo = MockAuthRepository();
    secure = InMemorySecureStore();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        secureStoreProvider.overrideWithValue(secure),
        cacheStoreProvider.overrideWithValue(InMemoryCacheStore()),
      ],
    );
    // Keep the autoDispose controller alive for the whole test.
    container.listen(loginControllerProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  LoginController controller() =>
      container.read(loginControllerProvider.notifier);

  void stubLogin(Future<Session> Function() answer) => when(
    () => repo.login(
      username: any(named: 'username'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) => answer());

  test('success signs in, stores the token and trims the username', () async {
    final session = demoSession();
    stubLogin(() async => session);

    final outcome = await controller().submit(
      username: '  demo.investor ',
      password: 'Demo@1234',
    );

    expect(outcome, LoginOutcome.success);
    verify(() => repo.login(username: 'demo.investor', password: 'Demo@1234'))
        .called(1);
    expect(container.read(sessionControllerProvider), isA<Authenticated>());
    expect(secure.values[SecureKeys.sessionToken], session.token);
    expect(secure.values.values, isNot(contains('Demo@1234')));
  });

  test('invalid credentials show the exact message', () async {
    stubLogin(() async => throw const InvalidCredentialsFailure());

    final outcome = await controller().submit(
      username: 'demo.investor',
      password: 'Wrong@1234',
    );

    expect(outcome, LoginOutcome.invalidCredentials);
    final state = container.read(loginControllerProvider);
    expect(state.errorMessage, 'Invalid username or password');
    expect(state.isSubmitting, isFalse);
    expect(container.read(sessionControllerProvider), isA<Unauthenticated>());
  });

  test('network failures map to friendly messages', () async {
    for (final (error, message) in [
      (const NoInternetFailure(), const NoInternetFailure().userMessage),
      (const TimeoutFailure(), const TimeoutFailure().userMessage),
      (const ServerFailure(503), const ServerFailure(503).userMessage),
    ]) {
      stubLogin(() async => throw error);
      final outcome = await controller().submit(
        username: 'demo.investor',
        password: 'Demo@1234',
      );
      expect(outcome, LoginOutcome.failed);
      expect(container.read(loginControllerProvider).errorMessage, message);
    }
  });

  test('a second submit while one is in flight is ignored', () async {
    final pending = Completer<Session>();
    stubLogin(() => pending.future);

    final first = controller().submit(
      username: 'demo.investor',
      password: 'Demo@1234',
    );
    expect(container.read(loginControllerProvider).isSubmitting, isTrue);
    final second = await controller().submit(
      username: 'demo.investor',
      password: 'Demo@1234',
    );

    expect(second, LoginOutcome.ignored);
    pending.complete(demoSession());
    expect(await first, LoginOutcome.success);
    verify(
      () => repo.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    ).called(1);
  });

  test(
    'password is obscured by default and the toggle survives a failed login',
    () async {
      expect(container.read(loginControllerProvider).obscurePassword, isTrue);
      controller().togglePasswordVisibility();
      expect(container.read(loginControllerProvider).obscurePassword, isFalse);

      stubLogin(() async => throw const InvalidCredentialsFailure());
      await controller().submit(
        username: 'demo.investor',
        password: 'Wrong@1234',
      );
      expect(container.read(loginControllerProvider).obscurePassword, isFalse);
    },
  );

  test('invalid input never reaches the repository', () async {
    final outcome = await controller().submit(
      username: 'ab',
      password: 'short',
    );
    expect(outcome, LoginOutcome.ignored);
    verifyNever(
      () => repo.login(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ),
    );
  });
}
