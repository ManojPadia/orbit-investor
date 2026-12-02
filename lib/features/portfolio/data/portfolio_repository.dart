import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/json/json_reader.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/cached_fetch.dart';
import '../../../core/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../domain/portfolio_summary.dart';

/// Reads portfolio data. Throws only `ApiException`s.
abstract interface class PortfolioRepository {
  /// `GET /portfolio/summary`, network-first with the encrypted cache as the
  /// offline fallback.
  Future<Fetched<PortfolioSummary>> fetchSummary();
}

class ApiPortfolioRepository implements PortfolioRepository {
  ApiPortfolioRepository(this._api, this._cache);

  final ApiClient _api;
  final CacheStore _cache;

  @override
  Future<Fetched<PortfolioSummary>> fetchSummary() => networkFirst(
    cache: _cache,
    cacheKey: CacheKeys.portfolioSummary,
    fetchRaw: () => _api.get(ApiEndpoints.portfolioSummary, parse: (b) => b),
    parse: (json) => PortfolioSummary.fromJson(asJsonObject(json)),
  );
}

final portfolioRepositoryProvider = Provider<PortfolioRepository>(
  (ref) => ApiPortfolioRepository(
    ref.watch(apiClientProvider),
    ref.watch(cacheStoreProvider),
  ),
);
