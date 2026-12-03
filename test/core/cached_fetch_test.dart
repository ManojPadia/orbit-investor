import 'dart:io';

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

  group('offline copy age', () {
    final savedAt = DateTime(2026, 12, 1, 9);

    Future<Fetched<int>> offlineAt(DateTime now) => networkFirst(
      cache: cache,
      cacheKey: 'k',
      fetchRaw: () async => throw const NoInternetException(),
      parse: (json) => (json! as Map)['v'] as int,
      maxAge: const Duration(days: 7),
      now: () => now,
    );

    setUp(() => cache.entries['k'] = CachedJson({'v': 1}, savedAt));

    test('a copy within the max age is served', () async {
      final r = await offlineAt(savedAt.add(const Duration(days: 7)));
      expect(r.data, 1);
      expect(r.cachedAt, savedAt);
    });

    test('an older copy is not shown: the real error is', () {
      expect(
        offlineAt(savedAt.add(const Duration(days: 7, seconds: 1))),
        throwsA(isA<NoInternetException>()),
      );
    });
  });

  test('rate limiting (429) also falls back to the cached copy', () async {
    await fetch(() async => {'v': 1});
    final r = await fetch(() async => throw const TooManyRequestsException());
    expect(r.isFromCache, isTrue);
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

  test('a failed cache write still returns the fresh data', () async {
    final r = await networkFirst(
      cache: _FailingWriteCache(),
      cacheKey: 'k',
      fetchRaw: () async => {'v': 7},
      parse: (json) => (json! as Map)['v'] as int,
    );
    expect(r.data, 7);
    expect(r.isFromCache, isFalse);
  });
}

/// A cache whose disk is full: every write throws.
class _FailingWriteCache extends InMemoryCacheStore {
  @override
  Future<void> write(String key, Object? json) =>
      throw const FileSystemException('No space left on device');
}
