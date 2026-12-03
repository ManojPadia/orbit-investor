import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/core/storage/cache_store.dart';
import 'package:orbit_investor/core/storage/secure_store.dart';
import 'package:orbit_investor/features/auth/application/session_controller.dart';
import 'package:orbit_investor/features/auth/data/session_storage.dart';
import 'package:orbit_investor/features/auth/domain/session.dart';

import '../../helpers/test_overrides.dart';

/// Brief 4.4: when a session ends, its token and the financial data it
/// cached must not stay on the device.
void main() {
  late InMemorySecureStore secure;
  late InMemoryCacheStore cache;

  setUp(() {
    secure = InMemorySecureStore();
    cache = InMemoryCacheStore();
  });

  ProviderContainer make({Session? initial}) {
    final c = ProviderContainer(
      overrides: [
        secureStoreProvider.overrideWithValue(secure),
        cacheStoreProvider.overrideWithValue(cache),
        initialSessionProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> seed(Session session) async {
    await SessionStorage(secure).save(session);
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
}
