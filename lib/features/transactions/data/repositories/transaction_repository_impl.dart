import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/data/json_reader.dart';
import '../../../../core/data/network/cached_fetch.dart';
import '../../../../core/data/storage/cache_store.dart';
import '../../../../core/domain/fetched.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_details.dart';
import '../../domain/entities/transaction_filter.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_data_source.dart';
import '../models/transaction_details_model.dart';
import '../models/transaction_model.dart';

/// Network-first: the remote data source, with the encrypted [CacheStore] as
/// the local fallback. Each page and filter is cached under its own key.
class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl(this._remote, this._cache);

  final TransactionRemoteDataSource _remote;
  final CacheStore _cache;

  @override
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
    TransactionFilter filter = TransactionFilter.none,
  }) =>
      networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.transactionsPage(
          page,
          pageSize,
          type: filter.type?.apiValue,
          status: filter.status?.apiValue,
        ),
        fetchRaw: () =>
            _remote.fetchPage(page: page, pageSize: pageSize, filter: filter),
        parse: (json) =>
            TransactionPageModel.fromJson(asJsonObject(json)).toEntity(),
      );

  @override
  Future<Fetched<TransactionDetails>> fetchDetails(String transactionId) =>
      networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.transactionDetails(transactionId),
        fetchRaw: () => _remote.fetchDetails(transactionId),
        parse: (json) =>
            TransactionDetailsModel.fromJson(asJsonObject(json)).toEntity(),
      );
}
