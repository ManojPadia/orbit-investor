import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/entities/session.dart';
import '../features/auth/presentation/providers/session_controller.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/calculator/presentation/screens/calculator_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/portfolio/presentation/screens/portfolio_screen.dart';
import '../features/portfolio/presentation/screens/scheme_details_screen.dart';
import '../features/transactions/domain/entities/transaction.dart';
import '../features/transactions/presentation/screens/transaction_details_screen.dart';
import '../features/transactions/presentation/screens/transaction_history_screen.dart';
import 'route_not_found_screen.dart';
import 'routes.dart';
import 'shell/app_shell.dart';

export 'routes.dart';

/// The app router.
///
/// Auth is enforced by a single redirect driven by [sessionControllerProvider]:
/// signed-out users always land on `/login`; signing in (or a session restored
/// at startup) goes to `/home`. `redirect` *replaces* the location, so after
/// login the back button cannot return to the login screen (LGN-07), and after
/// logout or session expiry it cannot return into the app.
///
/// Signed-in screens sit in a [StatefulShellRoute.indexedStack] (NAV-02/03):
/// one navigator per tab, kept alive in an `IndexedStack`, so each tab keeps
/// its own stack, scroll positions and widget state when the user switches
/// away, and sub-screens render inside the shell with the bottom bar visible.
final routerProvider = Provider<GoRouter>((ref) {
  final authChanges = ValueNotifier<AuthState>(
    ref.read(sessionControllerProvider),
  );
  ref
    ..listen(sessionControllerProvider, (_, next) => authChanges.value = next)
    ..onDispose(authChanges.dispose);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: authChanges,
    // Never go_router's default error page: it shows the raw exception.
    errorBuilder: (context, state) => const RouteNotFoundScreen(),
    redirect: (context, state) {
      final signedIn = authChanges.value is Authenticated;
      final atLogin = state.matchedLocation == Routes.login;
      if (!signedIn) return atLogin ? null : Routes.login;
      if (atLogin) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        // Branch order must match AppTab (Home, Portfolio, Calculator).
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'transactions',
                    builder: (context, state) =>
                        const TransactionHistoryScreen(),
                    routes: [
                      GoRoute(
                        path: ':transactionId',
                        builder: (context, state) => TransactionDetailsScreen(
                          transactionId: state.pathParameters['transactionId']!,
                          // TXD-01: the tapped row, if any, for the loading
                          // header. Absent on a deep link.
                          preview: switch (state.extra) {
                            final TransactionSummary row => row,
                            _ => null,
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.portfolio,
                builder: (context, state) => const PortfolioScreen(),
                routes: [
                  GoRoute(
                    path: 'schemes/:schemeCode',
                    builder: (context, state) => SchemeDetailsScreen(
                      schemeCode: state.pathParameters['schemeCode']!,
                      // POR-03: the tapped holding's folio. Kept out of the
                      // URL; absent on a deep link, when the first folio
                      // holding the scheme is used.
                      folioNumber: switch (state.extra) {
                        final String folio => folio,
                        _ => null,
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.calculator,
                builder: (context, state) => const CalculatorScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
