import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/network/api_exception.dart';
import 'package:orbit_investor/core/network/cached_fetch.dart';
import 'package:orbit_investor/core/storage/cache_store.dart';

void main() {
  late InMemoryCacheStore cache;

  setUp(() => cache = InMemoryCacheStore());

  Future<Fetched<int>> fetch(Future<Object?> Function() raw) => networkFirst(
        cache: cache,
        cacheKey: 'k',
        fetchRaw: raw,
        parse: (json) => (json! as Map)['v'] as int,
      );

  test('fresh data is returned and cached', () async {
    final r = await fetch(() async => {'v': 1});
    expect(r.data, 1);
    expect(r.isFromCache, isFalse);
    expect(cache.entries['k']?.data, {'v': 1});
  });

  test('offline falls back to the cached copy, flagged as stale', () async {
    await fetch(() async => {'v': 1});
    final r = await fetch(() async => throw const NoInternetException());
    expect(r.data, 1);
    expect(r.isFromCache, isTrue);
  });

  test('offline without a cache rethrows the original error', () {
    expect(
      fetch(() async => throw const TimeoutException()),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('404 is not hidden by the cache', () async {
    await fetch(() async => {'v': 1});
    expect(
      fetch(() async => throw const NotFoundException()),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('malformed fresh data becomes InvalidResponseException', () {
    expect(
      fetch(() async => {'v': 'not-an-int'}),
      throwsA(isA<InvalidResponseException>()),
    );
  });
}
