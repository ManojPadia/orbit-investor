import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/json/json_reader.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/cached_fetch.dart';
import '../../../core/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../domain/holding.dart';
import '../domain/portfolio_summary.dart';
import '../domain/scheme_details.dart';

/// Reads portfolio data. Throws only `ApiException`s.
abstract interface class PortfolioRepository {
  /// `GET /portfolio/summary`, network-first with the encrypted cache as the
  /// offline fallback.
  Future<Fetched<PortfolioSummary>> fetchSummary();

  /// `GET /portfolio/holdings` (POR-01/02).
  Future<Fetched<Holdings>> fetchHoldings();

  /// `GET /schemes/{schemeCode}?folio={folio}` (SCH-01). Throws
  /// `NotFoundException` when the scheme is not held in that folio (SCH-04).
  Future<Fetched<SchemeDetails>> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  });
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

  @override
  Future<Fetched<Holdings>> fetchHoldings() => networkFirst(
    cache: _cache,
    cacheKey: CacheKeys.holdings,
    fetchRaw: () => _api.get(ApiEndpoints.holdings, parse: (b) => b),
    parse: (json) => Holdings.fromJson(asJsonObject(json)),
  );

  @override
  Future<Fetched<SchemeDetails>> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  }) => networkFirst(
    cache: _cache,
    cacheKey: CacheKeys.scheme(schemeCode, folioNumber),
    // The folio query parameter is part of the brief's 5.4 contract; it
    // travels only in the API request, never in an app route.
    fetchRaw: () => _api.get(
      ApiEndpoints.scheme(schemeCode),
      query: {'folio': folioNumber},
      parse: (b) => b,
    ),
    parse: (json) => SchemeDetails.fromJson(asJsonObject(json)),
  );
}

final portfolioRepositoryProvider = Provider<PortfolioRepository>(
  (ref) => ApiPortfolioRepository(
    ref.watch(apiClientProvider),
    ref.watch(cacheStoreProvider),
  ),
);
