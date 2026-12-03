/// REST endpoints of the investor API. See README › "Mock API".
abstract final class ApiEndpoints {
  /// Base URL of the (mock) backend. Requests to this host are answered by
  /// `MockApiInterceptor`; point it at a real server to go live.
  static const baseUrl = 'https://api.orbit-mf.mock/v1';

  static const login = '/auth/login';
  static const portfolioSummary = '/portfolio/summary';
  static const holdings = '/portfolio/holdings';
  static String scheme(String schemeCode) =>
      '/schemes/${Uri.encodeComponent(schemeCode)}';
  static const transactions = '/transactions';
  static String transaction(String id) =>
      '/transactions/${Uri.encodeComponent(id)}';
  static const activeSips = '/sips/active';
}
