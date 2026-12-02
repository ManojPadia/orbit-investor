import 'package:flutter/foundation.dart';

/// Widget keys, shared by the widgets and the widget tests that find them.
///
/// Tests must use these constants, never `Key('...')` literals, so renaming a
/// key can't silently break a finder.
abstract final class AppKeys {
  // Login (SCR-01).
  static const loginUsername = Key('login_username');
  static const loginPassword = Key('login_password');
  static const loginTogglePassword = Key('login_toggle_password');
  static const loginSubmit = Key('login_submit');
  static const loginBanner = Key('login_banner');

  // Shell and bottom navigation.
  static const bottomNav = Key('bottom_nav');
  static const exitCancel = Key('exit_cancel');
  static const exitConfirm = Key('exit_confirm');

  /// The bottom-bar destination for the tab named [tabName] (`AppTab.name`).
  static Key tab(String tabName) => ValueKey('tab_$tabName');

  // Home (SCR-02).
  static const logout = Key('logout');
  static const homeList = Key('home_list');
  static const homeSummarySection = Key('home_summary_section');
  static const homeViewPortfolio = Key('home_view_portfolio');
  static const homePrivacyToggle = Key('home_privacy_toggle');
  static const homePerformanceChart = Key('home_performance_chart');
  static const homeQuickActions = Key('home_quick_actions');
  static const homeAllocationSection = Key('home_allocation_section');
  static const homeAllocationChart = Key('home_allocation_chart');
  static const homeSipsSection = Key('home_sips_section');
  static const homeSipsEmptyAction = Key('home_sips_empty_action');
  static const homeRecentSection = Key('home_recent_section');
  static const homeViewTransactions = Key('home_view_transactions');
  static const sipDetailsSheet = Key('sip_details_sheet');

  /// The quick-action tile named [name] (`QuickAction.name`).
  static Key quickAction(String name) => ValueKey('quick_action_$name');

  /// The SIP card for [sipId].
  static Key sipCard(String sipId) => ValueKey('sip_card_$sipId');

  /// The shared transaction row for [transactionId] (HOM-14).
  static Key transactionRow(String transactionId) =>
      ValueKey('transaction_row_$transactionId');

  // Calculator (SCR-07).
  /// The mode segment named [mode] (`CalculatorMode.name`).
  static Key calculatorMode(String mode) => ValueKey('calculator_mode_$mode');

  // Transaction history (SCR-03).
  static const transactionsList = Key('transactions_list');
  static const transactionsLoadingMore = Key('transactions_loading_more');
  static const transactionsEndOfList = Key('transactions_end_of_list');
  static const transactionsPageRetry = Key('transactions_page_retry');
  static const transactionsClearFilters = Key('transactions_clear_filters');

  /// The type chip for [value] (`TransactionType.name`, or `all`).
  static Key typeFilter(String value) => ValueKey('type_filter_$value');

  /// The status chip for [value] (`TransactionStatus.name`, or `all`).
  static Key statusFilter(String value) => ValueKey('status_filter_$value');

  // Transaction details (SCR-04).
  static const transactionDetailsBody = Key('transaction_details_body');
  static const transactionFailureBox = Key('transaction_failure_box');
  static const transactionCopyId = Key('transaction_copy_id');
  static const transactionShare = Key('transaction_share');
  static const transactionStatusTimeline = Key('transaction_status_timeline');
  static const transactionNotFoundBack = Key('transaction_not_found_back');

  // Portfolio (SCR-05 / SCR-06).
  static const portfolioOpenScheme = Key('portfolio_open_scheme');
}
