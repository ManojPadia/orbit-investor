import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/json/json_reader.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/cached_fetch.dart';
import '../../../core/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../domain/sip.dart';

/// Reads the investor's SIPs. Throws only `ApiException`s.
abstract interface class SipRepository {
  /// `GET /sips/active`, network-first with the encrypted cache fallback.
  Future<Fetched<ActiveSips>> fetchActiveSips();
}

class ApiSipRepository implements SipRepository {
  ApiSipRepository(this._api, this._cache);

  final ApiClient _api;
  final CacheStore _cache;

  @override
  Future<Fetched<ActiveSips>> fetchActiveSips() => networkFirst(
    cache: _cache,
    cacheKey: CacheKeys.activeSips,
    fetchRaw: () => _api.get(ApiEndpoints.activeSips, parse: (b) => b),
    parse: (json) => ActiveSips.fromJson(asJsonObject(json)),
  );
}

final sipRepositoryProvider = Provider<SipRepository>(
  (ref) => ApiSipRepository(
    ref.watch(apiClientProvider),
    ref.watch(cacheStoreProvider),
  ),
);
