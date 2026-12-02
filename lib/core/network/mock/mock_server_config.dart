import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';

/// A failure the mock server can be told to produce, to demo error states.
enum SimulatedFailure {
  none(AppStrings.devFailureNone),
  noInternet(AppStrings.devFailureNoInternet),
  timeout(AppStrings.devFailureTimeout),
  serverError(AppStrings.devFailureServerError),
  unauthorized(AppStrings.devFailureUnauthorized);

  const SimulatedFailure(this.label);
  final String label;
}

/// Groups of endpoints a simulated failure can target.
enum MockEndpointGroup {
  all(AppStrings.devTargetAll),
  login(AppStrings.devTargetLogin),
  portfolioSummary(AppStrings.devTargetPortfolioSummary),
  holdings(AppStrings.devTargetHoldings),
  scheme(AppStrings.devTargetScheme),
  transactions(AppStrings.devTargetTransactions),
  transactionDetails(AppStrings.devTargetTransactionDetails),
  sips(AppStrings.devTargetSips);

  const MockEndpointGroup(this.label);
  final String label;

  static MockEndpointGroup of(String path) {
    final s = Uri.parse(path).pathSegments;
    return switch (s) {
      ['auth', ...] => login,
      ['portfolio', 'summary'] => portfolioSummary,
      ['portfolio', 'holdings'] => holdings,
      ['schemes', ...] => scheme,
      ['transactions'] => transactions,
      ['transactions', _] => transactionDetails,
      ['sips', ...] => sips,
      _ => all,
    };
  }
}

/// Behaviour of the mock server. Changed at runtime from the debug-only
/// "Developer settings" sheet; never available in release builds.
class MockServerConfig {
  const MockServerConfig({
    this.latency = AppConstants.defaultMockLatency,
    this.failure = SimulatedFailure.none,
    this.target = MockEndpointGroup.all,
    this.failTransactionPagesAfterFirst = false,
  });

  /// Simulated network latency for every request.
  final Duration latency;

  /// The failure to inject, if any.
  final SimulatedFailure failure;

  /// Which endpoints [failure] applies to.
  final MockEndpointGroup target;

  /// Fail page 2+ of the transaction list with a server error, to demo the
  /// inline "Retry" at the bottom of a paginated list.
  final bool failTransactionPagesAfterFirst;

  bool appliesTo(String path) =>
      failure != SimulatedFailure.none &&
      (target == MockEndpointGroup.all || MockEndpointGroup.of(path) == target);

  MockServerConfig copyWith({
    Duration? latency,
    SimulatedFailure? failure,
    MockEndpointGroup? target,
    bool? failTransactionPagesAfterFirst,
  }) =>
      MockServerConfig(
        latency: latency ?? this.latency,
        failure: failure ?? this.failure,
        target: target ?? this.target,
        failTransactionPagesAfterFirst:
            failTransactionPagesAfterFirst ?? this.failTransactionPagesAfterFirst,
      );
}
