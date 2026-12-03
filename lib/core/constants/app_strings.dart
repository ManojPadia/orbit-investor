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
  static const errorBadRequest =
      'We could not process this request. Please check the details and try again.';
  static const errorForbidden = 'You do not have access to this information.';
  static const errorTooManyRequests =
      'Too many requests. Please wait a moment and try again.';

  // Login (SCR-01).
  static const loginTitle = 'Welcome back';
  static const loginSubtitle = 'Log in to track your mutual fund investments.';
  static const usernameLabel = 'Username';
  static const passwordLabel = 'Password';
  static const showPassword = 'Show password';
  static const hidePassword = 'Hide password';
  static const loginButton = 'Log in';
  static const loggingIn = 'Logging in';
  static const loginDemoHint =
      'Demo: demo.investor / Demo@1234\n'
      'Long-press the logo (or, once signed in, the greeting) for developer '
      'settings.';

  // Login validation (LGN-01 / LGN-02): exact wording from the brief.
  static const usernameRequired = 'Please enter your username';
  static const usernameLength =
      'Username must be '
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
  static const logoutTitle = 'Log out?';
  static const logoutMessage =
      'You will need to log in again to see your portfolio.';

  // A · Portfolio summary (HOM-01..05).
  static const portfolioSummaryTitle = 'Portfolio Summary';
  static String asOn(String date) => 'As on $date';
  static const currentValue = 'Current value';
  static const invested = 'Invested';
  static const returns = 'Returns';
  static const viewPortfolio = 'View Portfolio';
  static const showAmounts = 'Show amounts';
  static const hideAmounts = 'Hide amounts';
  static const maskedAmount = '₹ ••••••';
  static String performanceCaption(String period) =>
      'Current value vs amount invested · $period';
  static const performanceUnavailable =
      'Performance history is not available yet';
  static const performanceChartSemantics =
      'Chart of current value against amount invested over time';

  // B · Quick actions (HOM-06).
  static const quickActionsTitle = 'Quick Actions';
  static const actionInvest = 'Invest';
  static const actionRedeem = 'Redeem';
  static const actionStartSip = 'Start SIP';
  static const actionStatements = 'View Statements';
  static String comingSoon(String action) => '$action is coming soon';

  // C · Asset allocation (HOM-07 / HOM-08).
  static const assetAllocationTitle = 'Asset Allocation';
  static const allocationEmpty = 'No asset allocation to show yet';
  static const allocationChartSemantics = 'Asset allocation doughnut chart';

  // D · My SIPs (HOM-09..11).
  static const sipsTitle = 'My SIPs';
  static String sipsHeader(int count, String monthlyTotal) =>
      'My SIPs ($count) · $monthlyTotal/month';
  static const noActiveSips = 'You have no active SIPs';
  static const openSipCalculator = 'Plan a SIP';
  static const dueSoon = 'Due soon';
  static String nextInstalmentOn(String date) => 'Next: $date';
  static const sipDetailsTitle = 'SIP details';
  static const sipId = 'SIP ID';
  static const folio = 'Folio';
  static const sipAmount = 'Instalment amount';
  static const sipFrequency = 'Frequency';
  static const sipNextInstalment = 'Next instalment';
  static const sipStartDate = 'Start date';
  static const sipEndDate = 'End date';
  static const sipNoEndDate = 'Until cancelled';
  static const sipInstalmentsPaid = 'Instalments paid';
  static String instalmentsProgress(int paid, int? total) =>
      total == null ? '$paid' : '$paid of $total';

  // E · Recent transactions (HOM-12..14).
  static const recentTransactionsTitle = 'Recent Transactions';
  static const viewAll = 'View All';
  static const noTransactions = 'No transactions yet';

  /// Two short facts on one line: `SIP · 18 Nov 2026`.
  static String dotSeparated(String first, String second) => '$first · $second';

  /// One line of a chart tooltip: `Invested: ₹4,45,000.00`.
  static String labelledValue(String label, String value) => '$label: $value';

  // Transaction history (SCR-03, TXN-01..05).
  static const transactionHistoryTitle = 'Transaction History';
  static const noFilteredTransactions = 'No transactions match these filters';
  static const clearFilters = 'Clear filters';
  static const filterAll = 'All';
  static const filterByType = 'Filter by type';
  static const filterByStatus = 'Filter by status';
  static const endOfList = "You've reached the end";
  static const loadingMoreTransactions = 'Loading more transactions';

  // Transaction details (SCR-04, TXD-01..06).
  static const transactionDetailsTitle = 'Transaction Details';
  static const transactionNotFound = 'Transaction not found';
  static const transactionNotFoundMessage =
      'We could not find this transaction. It may have been removed.';
  static const goBack = 'Go back';

  // Unknown route (a bad deep link or a mistyped path).
  static const pageNotFound = 'Page not found';
  static const pageNotFoundMessage =
      'This page does not exist. It may have moved.';
  static const goHome = 'Go to Home';
  static const failureReason = 'Failure reason';
  static const detailsSchemeSection = 'Scheme';
  static const detailsTransactionSection = 'Transaction';
  static const detailsAllotmentSection = 'Allotment';
  static const detailsChargesSection = 'Charges';
  static const detailsPaymentSection = 'Payment';
  static const detailsTimelineSection = 'Status timeline';
  static const category = 'Category';
  static const transactionId = 'Transaction ID';
  static const transactionType = 'Type';
  static const transactionDate = 'Date';
  static const folioNumber = 'Folio number';
  static const instalmentNumber = 'Instalment';
  static const nav = 'NAV';
  static const navDate = 'NAV date';
  static const units = 'Units';
  static const awaitingAllotment = 'Awaiting allotment';
  static const stampDuty = 'Stamp duty';
  static const stt = 'STT';
  static const exitLoad = 'Exit load';
  static const totalCharges = 'Total charges';
  static const netAmount = 'Net amount';
  static const paymentMode = 'Payment mode';
  static const bankName = 'Bank';
  static const accountNumber = 'Account';
  static const copyTransactionId = 'Copy transaction ID';
  static const transactionIdCopied = 'Transaction ID copied';
  static const shareTransaction = 'Share transaction';

  /// TXD-06: what the share sheet receives. No payment or account details.
  static String transactionShareText({
    required String type,
    required String scheme,
    required String amount,
    required String date,
    required String status,
    required String transactionId,
  }) =>
      '$type of $amount in $scheme on $date: $status.\n'
      'Transaction ID: $transactionId';

  // Portfolio (SCR-05, POR-01..05).
  static const portfolioTitle = 'Portfolio';
  static const schemes = 'Schemes';
  static const folios = 'Folios';
  static const noInvestments = "You don't have any investments yet";
  static const sipActive = 'SIP active';
  static const sortBy = 'Sort by';
  static const sortByValue = 'Current value';
  static const sortByReturns = 'Returns %';
  static const sortByName = 'Scheme name';
  static String sortedBy(String sort) => 'Sorted by $sort';
  static const filterByCategory = 'Filter by category';
  static const noHoldingsInCategory = 'No holdings in this category';
  static const showAllCategories = 'Show all';
  static String holdingSemantics(String scheme, String folio) =>
      '$scheme, folio $folio. Opens scheme details.';

  // Scheme details (SCR-06, SCH-01..04).
  static const schemeDetailsTitle = 'Scheme Details';
  static const myHoldingSection = 'My holding';
  static const fundInfoSection = 'Fund information';
  static const activeSipSection = 'Active SIP';
  static const navHistorySection = 'NAV history';
  static const navHistoryChartSemantics = 'Line chart of the NAV over time';
  static const averageNav = 'Average NAV';
  static const currentNav = 'Current NAV';
  static String navAsOf(String nav, String date) => '$nav (as on $date)';
  static const investedAmount = 'Invested amount';
  static const riskometer = 'Riskometer';
  static String riskLabel(String level) => '$level risk';
  static const benchmark = 'Benchmark';
  static const fundManager = 'Fund manager';
  static const expenseRatio = 'Expense ratio';
  static const minSipAmount = 'Min. SIP amount';
  static const minLumpsumAmount = 'Min. lumpsum amount';
  static const schemeNotFound = 'Scheme not found';
  static const schemeNotFoundMessage =
      'This scheme is not held in your portfolio.';

  // Calculator (SCR-07).
  static const calculatorTitle = 'Calculator';
  static const calculatorModeSip = 'SIP';
  static const calculatorModeLumpsum = 'Lumpsum';
  static const calculatorAmountSip = 'Monthly investment';
  static const calculatorAmountLumpsum = 'Total investment';
  static const calculatorAnnualReturn = 'Expected return (p.a.)';
  static const calculatorYears = 'Time period';
  static const rupeePrefix = '₹ ';
  static const percentSuffix = '%';
  static const yearsSuffix = ' years';
  static const calculatorResultsTitle = 'Estimated value';
  static const calculatorInvested = 'Invested Amount';
  static const calculatorReturns = 'Estimated Returns';
  static const calculatorMaturity = 'Maturity Value';
  static const calculatorChartSemantics =
      'Doughnut chart of invested amount and estimated returns';
  static const calculatorResultsHidden =
      'Fix the highlighted fields to see your estimate.';

  /// CAL-07: exact wording from the brief.
  static const calculatorDisclaimer =
      'Calculations are estimates for illustration only. '
      'Mutual fund returns are not guaranteed.';

  // Calculator validation (CAL-03). The range message follows the brief's
  // example: "Enter an amount between ₹500 and ₹1,00,000".
  static const amountRequired = 'Enter an amount';
  static const amountNotWhole = 'Enter the amount in whole rupees';
  static String amountOutOfRange(String min, String max) =>
      'Enter an amount between $min and $max';
  static const annualReturnRequired = 'Enter the expected return';
  static const annualReturnNotNumber = 'Enter the return as a number, e.g. 12.5';
  static const annualReturnTooPrecise =
      'Use up to ${AppConstants.annualReturnMaxDecimals} decimal places';
  static const annualReturnOutOfRange =
      'Enter a return between ${AppConstants.annualReturnMin}% and '
      '${AppConstants.annualReturnMax}%';
  static const yearsRequired = 'Enter the number of years';
  static const yearsNotWhole = 'Enter the duration in whole years';
  static const yearsOutOfRange =
      'Enter a duration between ${AppConstants.yearsMin} and '
      '${AppConstants.yearsMax} years';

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
