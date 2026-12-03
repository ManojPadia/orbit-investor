import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/data/network/api_client.dart';
import '../../../../core/data/network/api_endpoints.dart';
import '../../domain/entities/transaction_filter.dart';

/// The transaction endpoints. Each returns the decoded JSON body unparsed,
/// so the repository can cache exactly what the server sent.
abstract interface class TransactionRemoteDataSource {
  /// `GET /transactions?page=&pageSize=&type=&status=`.
  Future<Object?> fetchPage({
    required int page,
    required int pageSize,
    required TransactionFilter filter,
  });

  /// `GET /transactions/{id}`.
  Future<Object?> fetchDetails(String transactionId);
}

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  const TransactionRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<Object?> fetchPage({
    required int page,
    required int pageSize,
    required TransactionFilter filter,
  }) {
    final type = filter.type?.apiValue;
    final status = filter.status?.apiValue;
    return _api.get(
      ApiEndpoints.transactions,
      query: {
        'page': page,
        'pageSize': pageSize,
        'type': ?type,
        'status': ?status,
      },
      parse: (body) => body,
    );
  }

  @override
  Future<Object?> fetchDetails(String transactionId) =>
      _api.get(ApiEndpoints.transaction(transactionId), parse: (body) => body);
}
