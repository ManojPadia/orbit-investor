import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/bootstrap.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/install_marker.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';

void main() {
  group('openCacheSafely', () {
    final secure = InMemorySecureStore();

    test('returns the opened cache when opening works', () async {
      final opened = InMemoryCacheStore();
      var resets = 0;
      final cache = await openCacheSafely(
        secure,
        open: (_) async => opened,
        reset: (_) async => resets++,
      );
      expect(cache, same(opened));
      expect(resets, 0);
    });

    test('resets and retries once when the first open throws', () async {
      final opened = InMemoryCacheStore();
      var attempts = 0;
      var resets = 0;
      final cache = await openCacheSafely(
        secure,
        open: (_) async {
          if (attempts++ == 0) throw StateError('keystore');
          return opened;
        },
        reset: (_) async => resets++,
      );
      expect(cache, same(opened));
      expect(resets, 1);
      expect(attempts, 2);
    });

    test('falls back to memory when the retry also fails', () async {
      final cache = await openCacheSafely(
        secure,
        open: (_) => throw StateError('keystore'),
        reset: (_) async {},
      );
      expect(cache, isA<InMemoryCacheStore>());
    });

    test('falls back to memory when the reset itself fails', () async {
      final cache = await openCacheSafely(
        secure,
        open: (_) => throw StateError('keystore'),
        reset: (_) => throw StateError('keystore'),
      );
      expect(cache, isA<InMemoryCacheStore>());
    });
  });

  group('wipeSecretsOnFreshInstall', () {
    test('a fresh install clears leftover secrets and marks itself', () async {
      // E.g. iOS kept the previous installation's keychain items.
      final secure = InMemorySecureStore()
        ..values[SecureKeys.sessionToken] = 'old-token';
      final marker = InMemoryInstallMarker();

      await wipeSecretsOnFreshInstall(secure, marker);

      expect(secure.values, isEmpty);
      expect(marker.installed, isTrue);
    });

    test('a later launch keeps the secrets', () async {
      final secure = InMemorySecureStore()
        ..values[SecureKeys.sessionToken] = 'token';

      await wipeSecretsOnFreshInstall(
        secure,
        InMemoryInstallMarker(installed: true),
      );

      expect(secure.values[SecureKeys.sessionToken], 'token');
    });

    test('an unreadable marker wipes nothing and does not throw', () async {
      final secure = InMemorySecureStore()
        ..values[SecureKeys.sessionToken] = 'token';

      await wipeSecretsOnFreshInstall(secure, _BrokenMarker());

      expect(secure.values[SecureKeys.sessionToken], 'token');
    });
  });

  group('installErrorHandlers', () {
    late FlutterExceptionHandler? previousFlutter;
    late bool Function(Object, StackTrace)? previousPlatform;

    setUp(() {
      previousFlutter = FlutterError.onError;
      previousPlatform = PlatformDispatcher.instance.onError;
    });

    tearDown(() {
      FlutterError.onError = previousFlutter;
      PlatformDispatcher.instance.onError = previousPlatform;
    });

    test('reports uncaught async errors and marks them handled', () {
      final reported = <Object>[];
      installErrorHandlers(report: (error, _) => reported.add(error));
      final error = StateError('async');

      final handled =
          PlatformDispatcher.instance.onError!(error, StackTrace.empty);

      expect(handled, isTrue);
      expect(reported, [error]);
    });

    test('reports framework errors', () {
      final reported = <Object>[];
      installErrorHandlers(report: (error, _) => reported.add(error));
      final error = StateError('build');
      // Keep the test output clean: presentError would dump the details.
      final presented = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {};
      addTearDown(() => debugPrint = presented);

      FlutterError.onError!(FlutterErrorDetails(exception: error));

      expect(reported, [error]);
    });
  });
}

class _BrokenMarker implements InstallMarker {
  @override
  Future<bool> isFreshInstall() => throw StateError('disk');
  @override
  Future<void> markInstalled() => throw StateError('disk');
}
