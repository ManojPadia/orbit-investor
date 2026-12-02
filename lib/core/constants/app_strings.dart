import 'app_constants.dart';

/// Every user-visible string in the app, grouped by screen.
///
/// Pure Dart (no Flutter imports), so validators and exceptions in the domain
/// and data layers use it too. One place to review copy, and the single file
/// to swap for localisation later.
abstract final class AppStrings {
  // Brand.
  static const brandName = 'Orbit Mutual Fund';
  static const brandTagline = 'Investor';

  // Common.
  static const retry = 'Retry';
  static const cancel = 'Cancel';
  static const loading = 'Loading';
  static const nothingToShow = 'Nothing to show yet';
  static const other = 'Other';
  static String offlineSavedAt(String savedAt) =>
      'Offline · showing saved data from $savedAt';

  // Errors (shown via ApiException.userMessage).
  static const errorNoInternet =
      'No internet connection. Check your connection and try again.';
  static const errorTimeout =
      'The request timed out. Please try again in a moment.';
  static const errorServer =
      'Something went wrong on our side. Please try again later.';
  static const errorNotFound = 'We could not find what you were looking for.';
  static const errorInvalidCredentials = 'Invalid username or password';
  static const errorSessionExpired =
      'Your session has expired. Please log in again.';
  static const errorInvalidResponse =
      'We received an unexpected response. Please try again.';
  static const errorUnknown = 'Something went wrong. Please try again.';

  // Login (SCR-01).
  static const loginTitle = 'Welcome back';
  static const loginSubtitle = 'Log in to track your mutual fund investments.';
  static const usernameLabel = 'Username';
  static const passwordLabel = 'Password';
  static const showPassword = 'Show password';
  static const hidePassword = 'Hide password';
  static const loginButton = 'Log in';
  static const loggingIn = 'Logging in';
  static const loginDemoHint = 'Demo: demo.investor / Demo@1234\n'
      'Long-press the logo for developer settings.';

  // Login validation (LGN-01 / LGN-02): exact wording from the brief.
  static const usernameRequired = 'Please enter your username';
  static const usernameLength = 'Username must be '
      '${AppConstants.usernameMinLength}–${AppConstants.usernameMaxLength} '
      'characters';
  static const usernameInvalidChars =
      'Username can contain only letters, numbers, . and _';
  static const passwordRequired = 'Please enter your password';
  static const passwordTooShort =
      'Password must be at least ${AppConstants.passwordMinLength} characters';

  // Shell and bottom navigation (NAV-01 / NAV-04).
  static const tabHome = 'Home';
  static const tabPortfolio = 'Portfolio';
  static const tabCalculator = 'Calculator';
  static const exitTitle = 'Exit ${AppConstants.appName}?';
  static const exitMessage = 'Are you sure you want to close the app?';
  static const exitConfirm = 'Exit';

  // Home (SCR-02).
  static String greeting(String name) => 'Hello, $name';
  static const logout = 'Log out';
  static const homePlaceholder = 'Home dashboard arrives in Phase 3';
  static const viewAllTransactions = 'View all transactions';

  // Transactions (SCR-03 / SCR-04).
  static const transactionHistoryTitle = 'Transaction History';
  static const transactionHistoryPlaceholder =
      'Transaction history arrives in Phase 4';
  static const openTransaction = 'Open a transaction';
  static const transactionDetailsTitle = 'Transaction Details';
  static const transactionDetailsPlaceholder =
      'Transaction details arrive in Phase 4';

  // Portfolio (SCR-05 / SCR-06).
  static const portfolioTitle = 'Portfolio';
  static const portfolioPlaceholder = 'Portfolio holdings arrive in Phase 5';
  static const openScheme = 'Open a scheme';
  static const schemeDetailsTitle = 'Scheme Details';
  static const schemeDetailsPlaceholder = 'Scheme details arrive in Phase 5';

  // Calculator (SCR-07).
  static const calculatorTitle = 'Calculator';
  static const calculatorPlaceholder =
      'SIP / lumpsum calculator arrives in Phase 6';

  // Enum display labels (API values → text; unknown values show [other]).
  static const txnPurchase = 'Purchase';
  static const txnSip = 'SIP';
  static const txnRedemption = 'Redemption';
  static const txnSwitchIn = 'Switch In';
  static const txnSwitchOut = 'Switch Out';
  static const statusSuccess = 'Successful';
  static const statusPending = 'Pending';
  static const statusFailed = 'Failed';
  static const categoryEquity = 'Equity';
  static const categoryDebt = 'Debt';
  static const categoryHybrid = 'Hybrid';
  static const riskLow = 'Low';
  static const riskLowToModerate = 'Low to Moderate';
  static const riskModerate = 'Moderate';
  static const riskModeratelyHigh = 'Moderately High';
  static const riskHigh = 'High';
  static const riskVeryHigh = 'Very High';
  static const freqDaily = 'Daily';
  static const freqWeekly = 'Weekly';
  static const freqMonthly = 'Monthly';
  static const freqQuarterly = 'Quarterly';
  static const payMandate = 'Mandate (Auto-debit)';
  static const payNetBanking = 'Net Banking';
  static const payUpi = 'UPI';
  static const payBankTransfer = 'Bank Transfer';
  static const paySwitch = 'Switch';
  static const planDirect = 'Direct';
  static const planRegular = 'Regular';
  static const optionGrowth = 'Growth';
  static const optionIdcw = 'IDCW';

  // Developer settings (debug builds only).
  static const devTitle = 'Developer settings';
  static const devSubtitle = 'Controls the mock server. Debug builds only.';
  static const devSimulateFailure = 'Simulate failure';
  static const devAppliesTo = 'Applies to';
  static const devFailPagesAfterFirst = 'Fail transaction pages after page 1';
  static String devLatencyMs(int ms) => '$ms ms';
  static String devLatency(int ms) => 'Latency: ${devLatencyMs(ms)}';
  static const devReset = 'Reset to defaults';
  static const devFailureNone = 'None';
  static const devFailureNoInternet = 'No internet';
  static const devFailureTimeout = 'Timeout';
  static const devFailureServerError = 'Server error (500)';
  static const devFailureUnauthorized = 'Session expired (401)';
  static const devTargetAll = 'All endpoints';
  static const devTargetLogin = 'Login';
  static const devTargetPortfolioSummary = 'Portfolio summary';
  static const devTargetHoldings = 'Holdings';
  static const devTargetScheme = 'Scheme details';
  static const devTargetTransactions = 'Transaction list';
  static const devTargetTransactionDetails = 'Transaction details';
  static const devTargetSips = 'Active SIPs';
}
