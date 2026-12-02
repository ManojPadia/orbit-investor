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
  static const homeViewTransactions = Key('home_view_transactions');

  // Transactions (SCR-03 / SCR-04).
  static const transactionsOpenDetails = Key('transactions_open_details');

  // Portfolio (SCR-05 / SCR-06).
  static const portfolioOpenScheme = Key('portfolio_open_scheme');
}
