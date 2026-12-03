import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';
import 'package:orbit_investor/features/auth/data/datasources/session_local_data_source.dart';
import 'package:orbit_investor/features/auth/data/repositories/session_repository_impl.dart';

import '../../../helpers/test_overrides.dart';

/// Brief 4.4: a session and the financial data it cached start and end
/// together.
void main() {
  late InMemorySecureStore secure;
  late InMemoryCacheStore cache;
  late SessionRepositoryImpl repo;

  setUp(() {
    secure = InMemorySecureStore();
    cache = InMemoryCacheStore();
    repo = SessionRepositoryImpl(SecureSessionLocalDataSource(secure), cache);
  });

  test('start wipes data left from an earlier session, then saves', () async {
    await cache.write('portfolio_summary', {'currentValue': 1});
    final session = demoSession();

    await repo.start(session);

    expect(cache.entries, isEmpty);
    final restored = await repo.restore();
    expect(restored?.token, session.token);
    expect(restored?.investor.name, session.investor.name);
  });

  test('end forgets the token and the offline cache', () async {
    await repo.start(demoSession());
    await cache.write('portfolio_summary', {'currentValue': 1});

    await repo.end();

    expect(await repo.restore(), isNull);
    expect(secure.values, isEmpty);
    expect(cache.entries, isEmpty);
  });
}
