import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/json/json_reader.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/cached_fetch.dart';
import '../../../core/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../domain/transaction.dart';
import '../domain/transaction_details.dart';
import '../domain/transaction_filter.dart';

/// Reads transactions. Throws only `ApiException`s.
abstract interface class TransactionRepository {
  /// One page of `GET /transactions`, newest first. Pages are 1-based.
  /// [filter] is applied by the server (TXN-05).
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
    TransactionFilter filter = TransactionFilter.none,
  });

  /// `GET /transactions/{id}` (TXD-01). Throws `NotFoundException` for an
  /// unknown id (TXD-05).
  Future<Fetched<TransactionDetails>> fetchDetails(String transactionId);
}

class ApiTransactionRepository implements TransactionRepository {
  ApiTransactionRepository(this._api, this._cache);

  final ApiClient _api;
  final CacheStore _cache;

  @override
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
    TransactionFilter filter = TransactionFilter.none,
  }) {
    final type = filter.type?.apiValue;
    final status = filter.status?.apiValue;
    return networkFirst(
      cache: _cache,
      cacheKey: CacheKeys.transactionsPage(
        page,
        pageSize,
        type: type,
        status: status,
      ),
      fetchRaw: () => _api.get(
        ApiEndpoints.transactions,
        query: {
          'page': page,
          'pageSize': pageSize,
          'type': ?type,
          'status': ?status,
        },
        parse: (b) => b,
      ),
      parse: (json) => TransactionPage.fromJson(asJsonObject(json)),
    );
  }

  @override
  Future<Fetched<TransactionDetails>> fetchDetails(String transactionId) =>
      networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.transactionDetails(transactionId),
        fetchRaw: () =>
            _api.get(ApiEndpoints.transaction(transactionId), parse: (b) => b),
        parse: (json) => TransactionDetails.fromJson(asJsonObject(json)),
      );
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => ApiTransactionRepository(
    ref.watch(apiClientProvider),
    ref.watch(cacheStoreProvider),
  ),
);
