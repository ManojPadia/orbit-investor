import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/shell/app_shell.dart';
import 'package:orbit_investor/app/shell/exit_confirm_dialog.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/features/home/presentation/screens/home_screen.dart';
import 'package:orbit_investor/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:orbit_investor/features/portfolio/presentation/widgets/holding_card.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_details_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_history_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/widgets/transaction_row.dart';

import '../helpers/test_overrides.dart';

void main() {
  final bottomNav = find.byKey(AppKeys.bottomNav);
  Finder tab(AppTab tab) => find.byKey(AppKeys.tab(tab.name));

  /// Starts the app signed in, on the Home tab. Returns a counter of exits.
  Future<List<int>> pumpSignedIn(WidgetTester tester) async {
    final exits = <int>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testOverrides(initialSession: demoSession()),
          appExitProvider.overrideWithValue(() async => exits.add(1)),
        ],
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    return exits;
  }

  /// Sends the platform's Back (Android system back button / gesture).
  Future<void> pressSystemBack(WidgetTester tester) async {
    final message = const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute'));
    await tester.binding.defaultBinaryMessenger
        .handlePlatformMessage('flutter/navigation', message, (_) {});
    await tester.pumpAndSettle();
  }

  /// Scrolls Home to "View All" (Recent Transactions, below the fold) and
  /// opens Transaction History.
  Future<void> openHistory(WidgetTester tester) async {
    final viewAll = find.byKey(AppKeys.homeViewTransactions);
    await tester.scrollUntilVisible(
      viewAll,
      300,
      scrollable: find.descendant(
        of: find.byKey(AppKeys.homeList),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(viewAll);
    await tester.pumpAndSettle();
  }

  /// Opens Scheme Details from the first holding on the Portfolio tab.
  Future<void> openFirstScheme(WidgetTester tester) async {
    final first = find.byType(HoldingCard).first;
    await tester.ensureVisible(first);
    await tester.pumpAndSettle();
    await tester.tap(first);
    await tester.pumpAndSettle();
  }

  /// Opens Details from the first row of Transaction History.
  Future<void> openFirstTransaction(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byKey(AppKeys.transactionsList),
        matching: find.byType(TransactionRow),
      ).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapTab(WidgetTester tester, AppTab target) async {
    await tester.tap(tab(target));
    await tester.pumpAndSettle();
  }

  /// Disposes the ProviderScope so the session-expiry timer is cancelled.
  Future<void> tearDownApp(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  int selectedIndex(WidgetTester tester) =>
      tester.widget<NavigationBar>(bottomNav).selectedIndex;

  testWidgets('NAV-01: three tabs, Home / Portfolio / Calculator, Home selected',
      (tester) async {
    await pumpSignedIn(tester);

    final labels = tester
        .widgetList<NavigationDestination>(
          find.descendant(of: bottomNav, matching: find.byType(NavigationDestination)),
        )
        .map((d) => d.label)
        .toList();
    expect(labels, [AppStrings.tabHome, AppStrings.tabPortfolio, AppStrings.tabCalculator]);

    // Visually in that order, left to right.
    final xs = AppTab.values.map((t) => tester.getCenter(tab(t)).dx).toList();
    expect(xs, orderedEquals([...xs]..sort()));

    expect(selectedIndex(tester), 0);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tapTab(tester, AppTab.calculator);
    expect(selectedIndex(tester), 2);
    expect(find.text(AppStrings.calculatorTitle), findsWidgets);
    await tearDownApp(tester);
  });

  testWidgets('NAV-02: the bar stays visible on sub-screens', (tester) async {
    await pumpSignedIn(tester);

    await openHistory(tester);
    expect(find.byType(TransactionHistoryScreen), findsOneWidget);
    expect(bottomNav, findsOneWidget);
    expect(selectedIndex(tester), 0);

    await openFirstTransaction(tester);
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);
    expect(bottomNav, findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('NAV-03: each tab keeps its own stack across switches', (tester) async {
    await pumpSignedIn(tester);

    await openHistory(tester);
    await tapTab(tester, AppTab.portfolio);
    await openFirstScheme(tester);
    expect(find.text(AppStrings.schemeDetailsTitle), findsOneWidget);

    await tapTab(tester, AppTab.home);
    expect(find.byType(TransactionHistoryScreen), findsOneWidget);

    await tapTab(tester, AppTab.portfolio);
    expect(find.text(AppStrings.schemeDetailsTitle), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('NAV-04: Back pops within the current tab first', (tester) async {
    await pumpSignedIn(tester);
    await tapTab(tester, AppTab.portfolio);
    await openFirstScheme(tester);

    await pressSystemBack(tester);
    expect(find.byType(PortfolioScreen), findsOneWidget);
    expect(selectedIndex(tester), 1);
    await tearDownApp(tester);
  });

  testWidgets('NAV-04: Back on a non-Home tab root switches to Home', (tester) async {
    final exits = await pumpSignedIn(tester);
    await tapTab(tester, AppTab.portfolio);

    await pressSystemBack(tester);
    expect(selectedIndex(tester), 0);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ExitConfirmDialog), findsNothing);
    expect(exits, isEmpty);
    await tearDownApp(tester);
  });

  testWidgets('NAV-04: Back on the Home root asks before exiting', (tester) async {
    final exits = await pumpSignedIn(tester);

    await pressSystemBack(tester);
    expect(find.byType(ExitConfirmDialog), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.exitCancel));
    await tester.pumpAndSettle();
    expect(find.byType(ExitConfirmDialog), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(exits, isEmpty);

    await pressSystemBack(tester);
    await tester.tap(find.byKey(AppKeys.exitConfirm));
    await tester.pumpAndSettle();
    expect(exits, hasLength(1));
    await tearDownApp(tester);
  });

  testWidgets('NAV-05: re-tapping the selected tab pops it to its root', (tester) async {
    await pumpSignedIn(tester);
    await openHistory(tester);
    await openFirstTransaction(tester);
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);

    await tapTab(tester, AppTab.home);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(TransactionHistoryScreen), findsNothing);
    expect(find.byType(TransactionDetailsScreen), findsNothing);
    await tearDownApp(tester);
  });
}
