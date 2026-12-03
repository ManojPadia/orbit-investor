/// App-level configuration: names, limits, timeouts and durations.
///
/// Pure Dart (no Flutter imports), so domain and data code can use it too.
/// User-visible text lives in `AppStrings`, layout numbers in `app_dimens.dart`,
/// widget keys in `AppKeys`.
abstract final class AppConstants {
  static const appName = 'Orbit Investor';

  // Networking.
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);
  static const sendTimeout = Duration(seconds: 10);

  // Login rules (LGN-01 / LGN-02).
  static const usernameMinLength = 4;
  static const usernameMaxLength = 30;
  static const passwordMinLength = 8;

  /// Hard caps on what the fields accept at all, so malformed or huge input
  /// never reaches the API or storage. Larger than the validation limits, so
  /// the user still sees the "4–30 characters" message.
  static const usernameInputCap = 64;
  static const passwordInputCap = 128;

  /// Offline fallback: a saved response older than this is not shown. A
  /// week-old NAV is still useful offline context; a months-old one would
  /// mislead the investor about what they hold.
  static const offlineCacheMaxAge = Duration(days: 7);

  // Developer tools and the mock server.
  /// `--dart-define` that enables developer tools in a release (demo) build.
  static const devToolsDefine = 'DEV_TOOLS';
  static const defaultMockLatency = Duration(milliseconds: 900);
  static const maxMockLatencyMs = 4000;
  static const mockLatencySliderSteps = 16;

  // Animation.
  static const skeletonPulseDuration = Duration(milliseconds: 900);

  // Home dashboard (SCR-02).
  /// HOM-12: Home shows the latest five transactions.
  static const homeRecentTransactionCount = 5;

  /// HOM-11: a SIP is "due soon" when its next instalment is at most this
  /// many days away.
  static const sipDueSoonDays = 7;

  // Transaction history (SCR-03).
  /// TXN-02: the brief's suggested page size.
  static const transactionPageSize = 10;

  // Returns calculator (SCR-07, CAL-02): ranges and defaults from the brief.
  static const sipAmountMin = 500;
  static const sipAmountMax = 100000;
  static const sipAmountDefault = 10000;
  static const lumpsumAmountMin = 1000;
  static const lumpsumAmountMax = 10000000;
  static const lumpsumAmountDefault = 100000;
  static const annualReturnMin = 1;
  static const annualReturnMax = 30;
  static const annualReturnDefault = 12;
  static const annualReturnMaxDecimals = 2;
  static const yearsMin = 1;
  static const yearsMax = 40;
  static const yearsDefault = 10;

  /// Slider steps (CAL-08); typed values may be anything in range.
  static const sipAmountSliderStep = 500;
  static const lumpsumAmountSliderStep = 1000;
  static const annualReturnSliderStep = 0.5;

  /// Hard caps on what the calculator fields accept at all. One character
  /// longer than the largest valid value, so the user still sees the
  /// out-of-range message instead of a field that stops accepting input.
  static const amountInputCap = 9;
  static const annualReturnInputCap = 6;
  static const yearsInputCap = 3;
}

/// Keys of API responses in the encrypted offline cache.
abstract final class CacheKeys {
  static const portfolioSummary = 'portfolio_summary';
  static const activeSips = 'sips_active';
  static const holdings = 'portfolio_holdings';
  static String scheme(String schemeCode, String folioNumber) =>
      'scheme_${schemeCode}_$folioNumber';

  /// One page of the list; filters are part of the key so a filtered page
  /// never replaces the unfiltered one (TXN-05).
  static String transactionsPage(
    int page,
    int pageSize, {
    String? type,
    String? status,
  }) => 'transactions_p${page}_s${pageSize}_t${type ?? ''}_s${status ?? ''}';
  static String transactionDetails(String transactionId) =>
      'transaction_$transactionId';
}

/// HTTP status codes the app reacts to.
abstract final class HttpStatusCode {
  static const badRequest = 400;
  static const unauthorized = 401;
  static const forbidden = 403;
  static const notFound = 404;
  static const conflict = 409;
  static const unprocessableEntity = 422;
  static const tooManyRequests = 429;
  static const internalServerError = 500;
  static const serviceUnavailable = 503;

  /// Every status at or above this is a server failure.
  static const serverErrorMin = 500;
}
