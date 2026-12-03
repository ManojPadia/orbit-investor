import '../constants/app_constants.dart';
import '../logging/app_logger.dart';
import '../storage/cache_store.dart';
import 'api_exception.dart';
import 'error_mapper.dart';

/// Data plus where it came from. [cachedAt] is set when the network failed
/// and the value was served from the encrypted offline cache.
class Fetched<T> {
  const Fetched(this.data, {this.cachedAt});

  final T data;
  final DateTime? cachedAt;

  bool get isFromCache => cachedAt != null;
}

/// Network-first read with an encrypted offline fallback.
///
/// 1. Fetch the raw JSON and parse it into models.
/// 2. On success, store the raw JSON in the encrypted cache.
/// 3. If the network is unavailable (offline, timeout, 5xx, 429), serve the last
///    cached copy, flagged with its save time so the UI can say so - unless
///    it is older than [maxAge], when the original error is shown instead.
/// Errors that a cached copy cannot fix (401, 404, invalid response) are
/// rethrown unchanged.
Future<Fetched<T>> networkFirst<T>({
  required CacheStore cache,
  required String cacheKey,
  required Future<Object?> Function() fetchRaw,
  required T Function(Object? json) parse,
  Duration maxAge = AppConstants.offlineCacheMaxAge,
  DateTime Function() now = DateTime.now,
}) async {
  try {
    final raw = await fetchRaw();
    final T data;
    try {
      data = parse(raw);
    } on Object catch (e) {
      throw mapParseError(e);
    }
    await _tryWrite(cache, cacheKey, raw);
    return Fetched(data);
  } on ApiException catch (error) {
    final canFallBack = error is NoInternetException ||
        error is TimeoutException ||
        error is ServerException ||
        error is TooManyRequestsException;
    if (!canFallBack) rethrow;

    final cached = await cache.read(cacheKey);
    if (cached == null || now().difference(cached.savedAt) > maxAge) rethrow;
    try {
      // Not the key itself: scheme keys contain the folio number.
      AppLogger.debug('Serving a response from the offline cache');
      return Fetched(parse(cached.data), cachedAt: cached.savedAt);
    } on Object {
      // An unreadable cache entry must not hide the real error.
      throw error;
    }
  }
}

/// Saves [raw] for offline use. The cache is best-effort: a failed write
/// (disk full, damaged box) must never discard fresh data the user is waiting
/// for, so it is logged and swallowed.
Future<void> _tryWrite(CacheStore cache, String key, Object? raw) async {
  try {
    await cache.write(key, raw);
  } on Object catch (e) {
    // The error type only: never the key (it can hold a folio) or the data.
    AppLogger.warn('Offline cache write failed: ${e.runtimeType}');
  }
}
