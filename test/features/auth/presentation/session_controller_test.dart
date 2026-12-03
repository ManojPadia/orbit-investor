import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';
import 'package:orbit_investor/core/presentation/lifecycle/app_lifecycle.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/features/auth/data/datasources/session_local_data_source.dart';
import 'package:orbit_investor/features/auth/data/models/session_model.dart';
import 'package:orbit_investor/features/auth/domain/entities/session.dart';
import 'package:orbit_investor/features/auth/presentation/providers/session_controller.dart';

import '../../../helpers/test_overrides.dart';

/// Brief 4.4: when a session ends, its token and the financial data it
/// cached must not stay on the device.
void main() {
  late InMemorySecureStore secure;
  late InMemoryCacheStore cache;

  setUp(() {
    secure = InMemorySecureStore();
    cache = InMemoryCacheStore();
  });

  ProviderContainer make({Session? initial, DateTime Function()? clock}) {
    final c = ProviderContainer(
      overrides: [
        if (clock != null) clockProvider.overrideWithValue(clock),
        secureStoreProvider.overrideWithValue(secure),
        cacheStoreProvider.overrideWithValue(cache),
        initialSessionProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> seed(Session session) async {
    await SecureSessionLocalDataSource(secure)
        .save(SessionModel.fromEntity(session));
    await cache.write('portfolio_summary', {'currentValue': 510273.22});
  }

  test('logout wipes the token and the offline cache', () async {
    final session = demoSession();
    await seed(session);
    final c = make(initial: session);
    expect(c.read(sessionControllerProvider), isA<Authenticated>());

    await c.read(sessionControllerProvider.notifier).logout();

    expect(
      c.read(sessionControllerProvider),
      isA<Unauthenticated>().having((s) => s.sessionExpired, 'expired', false),
    );
    expect(secure.values[SecureKeys.sessionToken], isNull);
    expect(cache.entries, isEmpty);
  });

  test('expiry wipes the token and the offline cache', () async {
    final session = demoSession();
    await seed(session);
    final c = make(initial: session);

    await c.read(sessionControllerProvider.notifier).expire();

    expect(
      c.read(sessionControllerProvider),
      isA<Unauthenticated>().having((s) => s.sessionExpired, 'expired', true),
    );
    expect(secure.values, isEmpty);
    expect(cache.entries, isEmpty);
  });

  test('a session that expired while the app was closed is dropped with '
      'its cached data at startup', () async {
    final stale = demoSession(validFor: const Duration(minutes: -1));
    await seed(stale);

    final c = make(initial: stale);
    expect(
      c.read(sessionControllerProvider),
      isA<Unauthenticated>().having((s) => s.sessionExpired, 'expired', true),
    );
    await pumpEventQueue();

    expect(secure.values, isEmpty);
    expect(cache.entries, isEmpty);
  });

  test('a new login never inherits an earlier offline cache', () async {
    // E.g. the previous session's keystore entry was unreadable at startup,
    // so nobody was signed in, but its cached responses are still on disk.
    await cache.write('portfolio_summary', {'currentValue': 1});
    final c = make();

    await c.read(sessionControllerProvider.notifier).signIn(demoSession());

    expect(cache.entries, isEmpty);
    expect(secure.values[SecureKeys.sessionToken], isNotNull);
    expect(c.read(sessionControllerProvider), isA<Authenticated>());
  });

  group('returning to the foreground', () {
    // The expiry Timer does not run while the app is suspended, so time is
    // moved with the injected clock instead.
    late DateTime now;
    DateTime clock() => now;

    void background(ProviderContainer c) =>
        c.read(appLifecycleProvider.notifier).set(AppLifecycleState.paused);
    void resume(ProviderContainer c) =>
        c.read(appLifecycleProvider.notifier).set(AppLifecycleState.resumed);

    setUp(() => now = DateTime.now());

    test('signs out when the session expired in the background', () async {
      final session = demoSession();
      await seed(session);
      final c = make(initial: session, clock: clock);
      expect(c.read(sessionControllerProvider), isA<Authenticated>());

      background(c);
      now = session.expiresAt.add(const Duration(seconds: 1));
      resume(c);
      await pumpEventQueue();

      expect(
        c.read(sessionControllerProvider),
        isA<Unauthenticated>().having((s) => s.sessionExpired, 'expired', true),
      );
      expect(secure.values, isEmpty);
      expect(cache.entries, isEmpty);
    });

    test('keeps a session that is still valid', () async {
      final session = demoSession();
      final c = make(initial: session, clock: clock);

      background(c);
      now = session.expiresAt.subtract(const Duration(minutes: 1));
      resume(c);
      await pumpEventQueue();

      expect(c.read(sessionControllerProvider), isA<Authenticated>());
    });
  });

  test('startup expiry uses the injected clock', () {
    final session = demoSession();
    final c = make(
      initial: session,
      clock: () => session.expiresAt.add(const Duration(seconds: 1)),
    );
    expect(
      c.read(sessionControllerProvider),
      isA<Unauthenticated>().having((s) => s.sessionExpired, 'expired', true),
    );
  });
}
