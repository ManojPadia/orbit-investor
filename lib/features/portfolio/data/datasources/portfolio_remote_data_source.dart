import '../../../../core/data/network/api_client.dart';
import '../../../../core/data/network/api_endpoints.dart';

/// The portfolio endpoints. Each returns the decoded JSON body unparsed, so
/// the repository can cache exactly what the server sent.
abstract interface class PortfolioRemoteDataSource {
  /// `GET /portfolio/summary`.
  Future<Object?> fetchSummary();

  /// `GET /portfolio/holdings`.
  Future<Object?> fetchHoldings();

  /// `GET /schemes/{schemeCode}?folio={folio}`.
  Future<Object?> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  });
}

class PortfolioRemoteDataSourceImpl implements PortfolioRemoteDataSource {
  const PortfolioRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<Object?> fetchSummary() =>
      _api.get(ApiEndpoints.portfolioSummary, parse: (body) => body);

  @override
  Future<Object?> fetchHoldings() =>
      _api.get(ApiEndpoints.holdings, parse: (body) => body);

  @override
  Future<Object?> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  }) =>
      // The folio query parameter is part of the brief's 5.4 contract; it
      // travels only in the API request, never in an app route.
      _api.get(
        ApiEndpoints.scheme(schemeCode),
        query: {'folio': folioNumber},
        parse: (body) => body,
      );
}
