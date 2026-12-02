import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/json/json_reader.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/cached_fetch.dart';
import '../../../core/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../domain/transaction.dart';

/// Reads transactions. Throws only `ApiException`s.
abstract interface class TransactionRepository {
  /// One page of `GET /transactions`, newest first. Pages are 1-based.
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
  });
}

class ApiTransactionRepository implements TransactionRepository {
  ApiTransactionRepository(this._api, this._cache);

  final ApiClient _api;
  final CacheStore _cache;

  @override
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
  }) => networkFirst(
    cache: _cache,
    cacheKey: CacheKeys.transactionsPage(page, pageSize),
    fetchRaw: () => _api.get(
      ApiEndpoints.transactions,
      query: {'page': page, 'pageSize': pageSize},
      parse: (b) => b,
    ),
    parse: (json) => TransactionPage.fromJson(asJsonObject(json)),
  );
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => ApiTransactionRepository(
    ref.watch(apiClientProvider),
    ref.watch(cacheStoreProvider),
  ),
);
