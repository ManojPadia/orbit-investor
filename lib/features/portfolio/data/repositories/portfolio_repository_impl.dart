import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/json_reader.dart';
import '../../../../core/data/network/cached_fetch.dart';
import '../../../../core/data/storage/cache_store.dart';
import '../../../../core/domain/fetched.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/portfolio_summary.dart';
import '../../domain/entities/scheme_details.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../datasources/portfolio_remote_data_source.dart';
import '../models/holding_model.dart';
import '../models/portfolio_summary_model.dart';
import '../models/scheme_details_model.dart';

/// Network-first: the remote data source, with the encrypted [CacheStore] as
/// the local fallback. JSON becomes models here and models become entities,
/// so nothing above this class sees the wire format.
class PortfolioRepositoryImpl implements PortfolioRepository {
  const PortfolioRepositoryImpl(this._remote, this._cache);

  final PortfolioRemoteDataSource _remote;
  final CacheStore _cache;

  @override
  Future<Fetched<PortfolioSummary>> fetchSummary() => networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.portfolioSummary,
        fetchRaw: _remote.fetchSummary,
        parse: (json) =>
            PortfolioSummaryModel.fromJson(asJsonObject(json)).toEntity(),
      );

  @override
  Future<Fetched<Holdings>> fetchHoldings() => networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.holdings,
        fetchRaw: _remote.fetchHoldings,
        parse: (json) => HoldingsModel.fromJson(asJsonObject(json)).toEntity(),
      );

  @override
  Future<Fetched<SchemeDetails>> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  }) =>
      networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.scheme(schemeCode, folioNumber),
        fetchRaw: () => _remote.fetchScheme(
          schemeCode: schemeCode,
          folioNumber: folioNumber,
        ),
        parse: (json) =>
            SchemeDetailsModel.fromJson(asJsonObject(json)).toEntity(),
      );
}
