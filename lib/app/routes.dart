/// Route paths, in one place. Screens navigate with these, never with string
/// literals. Path parameters carry only opaque ids (never personal data).
abstract final class Routes {
  static const login = '/login';

  // Home tab (branch 0).
  static const home = '/home';
  static const transactions = '/home/transactions';
  static String transactionDetails(String transactionId) =>
      '$transactions/${Uri.encodeComponent(transactionId)}';

  // Portfolio tab (branch 1).
  static const portfolio = '/portfolio';
  static String schemeDetails(String schemeCode) =>
      '$portfolio/schemes/${Uri.encodeComponent(schemeCode)}';

  // Calculator tab (branch 2).
  static const calculator = '/calculator';
}
