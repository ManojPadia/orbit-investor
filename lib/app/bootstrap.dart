import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../core/data/storage/cache_store.dart';
import '../core/data/storage/install_marker.dart';
import '../core/data/storage/secure_store.dart';
import '../core/logging/app_logger.dart';

/// Prepares Hive's directory. Never throws: if it fails, the cache falls back
/// to memory and the fresh-install check is skipped (see below).
Future<void> initLocalStorage() async {
  try {
    await Hive.initFlutter();
  } on Object catch (e) {
    AppLogger.warn('Local storage init failed: ${e.runtimeType}');
  }
}

/// iOS keeps Keychain items after the app is deleted, so a reinstall would
/// silently restore the previous installation's session and cache key. On
/// the first run of an installation, wipe every secret first.
///
/// Never throws. If the marker cannot be read, nothing is wiped: wrongly
/// signing a user out on every launch is worse than the rare reinstall case.
Future<void> wipeSecretsOnFreshInstall(
  SecureStore secureStore,
  InstallMarker marker,
) async {
  try {
    if (!await marker.isFreshInstall()) return;
    AppLogger.debug('Fresh install: clearing leftover secrets');
    await secureStore.deleteAll();
    await marker.markInstalled();
  } on Object catch (e) {
    AppLogger.warn('Fresh-install check failed: ${e.runtimeType}');
  }
}

/// Opens the offline cache, or resets it.
typedef CacheOpener = Future<CacheStore> Function(SecureStore secureStore);
typedef CacheReset = Future<void> Function(SecureStore secureStore);

/// Opens the encrypted offline cache without ever failing app startup.
///
/// `EncryptedHiveCacheStore.open` already recovers from a damaged box, but
/// the keystore itself can throw (a known Android Keystore failure after an
/// OS update or a restore). An exception before `runApp` is a blank screen,
/// so: try once, wipe the cache and its key and try again, and as a last
/// resort run this session on an in-memory cache. The cache only holds API
/// responses, so losing it costs offline data, never correctness.
Future<CacheStore> openCacheSafely(
  SecureStore secureStore, {
  CacheOpener open = _openEncryptedCache,
  CacheReset reset = EncryptedHiveCacheStore.reset,
}) async {
  try {
    return await open(secureStore);
  } on Object catch (e) {
    AppLogger.warn('Offline cache failed to open: ${e.runtimeType}');
  }
  try {
    await reset(secureStore);
    return await open(secureStore);
  } on Object catch (e) {
    AppLogger.warn('Offline cache unavailable, using memory: ${e.runtimeType}');
    return InMemoryCacheStore();
  }
}

Future<CacheStore> _openEncryptedCache(SecureStore secureStore) =>
    EncryptedHiveCacheStore.open(secureStore);

/// Receives every uncaught error. The default only logs the error *type*
/// (brief 4.4: errors can carry amounts or tokens in their text); a crash
/// reporter plugs in here.
typedef ErrorReporter = void Function(Object error, StackTrace? stack);

void _logErrorType(Object error, StackTrace? stack) =>
    AppLogger.error('Uncaught error: ${error.runtimeType}');

/// Routes uncaught framework and async errors to [report] instead of letting
/// them vanish (async) or reach the console with their full text (framework).
void installErrorHandlers({ErrorReporter report = _logErrorType}) {
  FlutterError.onError = (details) {
    // Debug builds keep Flutter's own red-screen diagnostics.
    if (kDebugMode) FlutterError.presentError(details);
    report(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    report(error, stack);
    return true; // handled: do not crash the app on a stray async error
  };
}
