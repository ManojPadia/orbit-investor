import '../../../../core/data/network/api_client.dart';
import '../../../../core/data/network/api_endpoints.dart';

/// `GET /sips/active`. Returns the decoded JSON body unparsed, so the
/// repository can cache exactly what the server sent.
abstract interface class SipRemoteDataSource {
  Future<Object?> fetchActiveSips();
}

class SipRemoteDataSourceImpl implements SipRemoteDataSource {
  const SipRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<Object?> fetchActiveSips() =>
      _api.get(ApiEndpoints.activeSips, parse: (body) => body);
}
