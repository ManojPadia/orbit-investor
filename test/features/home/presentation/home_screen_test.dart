import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/data/network/mock/mock_server_config.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/presentation/format/formatters.dart';
import 'package:orbit_investor/core/presentation/widgets/state_views.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/features/auth/domain/entities/session.dart';
import 'package:orbit_investor/features/auth/presentation/providers/session_controller.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/calculator/presentation/providers/calculator_mode_controller.dart';
import 'package:orbit_investor/features/calculator/presentation/screens/calculator_screen.dart';
import 'package:orbit_investor/features/home/presentation/screens/home_screen.dart';
import 'package:orbit_investor/features/portfolio/di.dart';
import 'package:orbit_investor/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:orbit_investor/features/sips/di.dart';
import 'package:orbit_investor/features/transactions/di.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_details_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_history_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/widgets/transaction_row.dart';

import '../../../helpers/home_fakes.dart';
import '../../../helpers/test_overrides.dart';

const _latency = Duration(milliseconds: 300);

void main() {
  final bottomNav = find.byKey(AppKeys.bottomNav);
  Finder inSection(Key section, Finder matching) =>
      find.descendant(of: find.byKey(section), matching: matching);
  Finder retryIn(Key section) =>
      inSection(section, find.text(AppStrings.retry));

  /// A tall window, so every Home section is built without scrolling.
  void useTallView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1290, 9000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// Signed-in app on the Home tab, real stack (Dio + mock backend) unless
  /// [extra] overrides a repository.
  Future<ProviderContainer> pumpHome(
    WidgetTester tester, {
    List<Override> extra = const [],
    MockServerConfig serverConfig = const MockServerConfig(latency: _latency),
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...testOverrides(
            initialSession: demoSession(),
            serverConfig: serverConfig,
          ),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 2, 9)),
          ...extra,
        ],
        child: const OrbitApp(),
      ),
    );
    if (settle) await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
  }

  /// Disposes the ProviderScope so the session-expiry timer is cancelled.
  Future<void> tearDownApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  ({
    FakePortfolioRepository p,
    FakeSipRepository s,
    FakeTransactionRepository t,
  })
  fakes() => (
    p: FakePortfolioRepository(Script.data(sampleSummary())),
    s: FakeSipRepository(Script.data(sampleSips())),
    t: FakeTransactionRepository(Script.data(samplePage())),
  );

  List<Override> overridesFor(
    ({
      FakePortfolioRepository p,
      FakeSipRepository s,
      FakeTransactionRepository t,
    })
    f,
  ) => [
    portfolioRepositoryProvider.overrideWithValue(f.p),
    sipRepositoryProvider.overrideWithValue(f.s),
    transactionRepositoryProvider.overrideWithValue(f.t),
  ];

  testWidgets('shows a loading skeleton in every data section first', (
    tester,
  ) async {
    useTallView(tester);
    await pumpHome(tester, settle: false);
    await tester.pump();

    for (final section in [
      AppKeys.homeSummarySection,
      AppKeys.homeAllocationSection,
      AppKeys.homeSipsSection,
      AppKeys.homeRecentSection,
    ]) {
      expect(inSection(section, find.byType(SkeletonBlock)), findsOneWidget);
    }
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonBlock), findsNothing);
    await tearDownApp(tester);
  });

  testWidgets('success: every section renders the API data', (tester) async {
    useTallView(tester);
    await pumpHome(tester);

    expect(find.text(AppStrings.greeting('Demo Investor')), findsOneWidget);
    // A · HOM-01/02: values exactly as the API sent them, signed + coloured.
    expect(find.text(Fmt.money(510279.27)), findsOneWidget);
    expect(find.text(Fmt.money(445000)), findsOneWidget);
    expect(
      find.text(AppStrings.asOn(Fmt.date(DateTime(2026, 11, 20)))),
      findsOneWidget,
    );
    final returns = find.text('+₹65,279.27 (+14.67%)');
    expect(returns, findsOneWidget);
    expect(tester.widget<Text>(returns).style?.color, const Color(0xFF1E9E4A));
    expect(find.byKey(AppKeys.homePerformanceChart), findsOneWidget);
    expect(find.text(AppStrings.performanceCaption('1Y')), findsOneWidget);
    // C · legend: label, percentage, value.
    expect(find.text('Equity'), findsOneWidget);
    expect(find.text('63.39%'), findsOneWidget);
    expect(find.text(Fmt.money(323468.26)), findsOneWidget);
    // D · header from the API summary; cards in API order.
    expect(
      find.text(AppStrings.sipsHeader(3, Fmt.money(10000))),
      findsOneWidget,
    );
    final cardXs = ['SIP000845', 'SIP000812', 'SIP000781']
        .map((id) => tester.getTopLeft(find.byKey(AppKeys.sipCard(id))).dx)
        .toList();
    expect(cardXs, orderedEquals([...cardXs]..sort()));
    // E · the latest five, newest first.
    final rows = inSection(
      AppKeys.homeRecentSection,
      find.byType(TransactionRow),
    );
    expect(rows, findsNWidgets(5));
    expect(find.byKey(AppKeys.transactionRow('TXN26111801')), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('HOM-15: a failed section shows Retry, the others still render; '
      'Retry reloads it', (tester) async {
    useTallView(tester);
    final container = await pumpHome(
      tester,
      serverConfig: const MockServerConfig(
        latency: _latency,
        failure: SimulatedFailure.serverError,
        target: MockEndpointGroup.sips,
      ),
    );

    expect(retryIn(AppKeys.homeSipsSection), findsOneWidget);
    expect(
      inSection(AppKeys.homeSipsSection, find.text(AppStrings.errorServer)),
      findsOneWidget,
    );
    expect(find.text(Fmt.money(510279.27)), findsOneWidget);
    expect(find.byType(TransactionRow), findsNWidgets(5));
    expect(find.text(AppStrings.retry), findsOneWidget);

    container
        .read(mockServerConfigProvider.notifier)
        .update(const MockServerConfig(latency: _latency));
    await tester.tap(retryIn(AppKeys.homeSipsSection));
    await tester.pump();
    // Retrying shows loading again, not the stale error.
    expect(
      inSection(AppKeys.homeSipsSection, find.byType(SkeletonBlock)),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.sipCard('SIP000845')), findsOneWidget);
    expect(find.text(AppStrings.retry), findsNothing);
    await tearDownApp(tester);
  });

  testWidgets(
    'summary failure: card and allocation show errors; Retry reloads',
    (tester) async {
      useTallView(tester);
      final f = fakes();
      f.p.script = Script.error(const TimeoutFailure());
      await pumpHome(tester, extra: overridesFor(f));

      expect(retryIn(AppKeys.homeSummarySection), findsOneWidget);
      expect(retryIn(AppKeys.homeAllocationSection), findsOneWidget);
      expect(find.text(AppStrings.errorTimeout), findsNWidgets(2));
      expect(find.byType(TransactionRow), findsNWidgets(5));

      f.p.script = Script.data(sampleSummary());
      await tester.tap(retryIn(AppKeys.homeSummarySection));
      await tester.pumpAndSettle();
      expect(find.text(Fmt.money(510279.27)), findsOneWidget);
      expect(f.p.calls, 2);
      expect(f.s.calls, 1);
      expect(f.t.calls, 1);
      await tearDownApp(tester);
    },
  );

  testWidgets('transactions failure: inline error; Retry reloads only it', (
    tester,
  ) async {
    useTallView(tester);
    final f = fakes();
    f.t.script = Script.error(const NoInternetFailure());
    await pumpHome(tester, extra: overridesFor(f));

    expect(
      inSection(
        AppKeys.homeRecentSection,
        find.text(AppStrings.errorNoInternet),
      ),
      findsOneWidget,
    );
    f.t.script = Script.data(samplePage());
    await tester.tap(retryIn(AppKeys.homeRecentSection));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionRow), findsNWidgets(5));
    expect((f.p.calls, f.s.calls, f.t.calls), (1, 1, 2));
    await tearDownApp(tester);
  });

  testWidgets('empty states: allocation, SIPs and transactions', (
    tester,
  ) async {
    useTallView(tester);
    final f = fakes();
    f.p.script = Script.data(sampleSummary(allocation: const []));
    f.s.script = Script.data(emptySips);
    f.t.script = Script.data(samplePage(count: 0));
    await pumpHome(tester, extra: overridesFor(f));

    // HOM-08: a message, never an empty chart.
    expect(find.text(AppStrings.allocationEmpty), findsOneWidget);
    expect(find.byKey(AppKeys.homeAllocationChart), findsNothing);
    expect(find.text(AppStrings.noActiveSips), findsOneWidget);
    expect(
      inSection(AppKeys.homeSipsSection, find.text(AppStrings.sipsTitle)),
      findsOneWidget,
    );
    expect(find.text(AppStrings.noTransactions), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('HOM-10: empty SIPs button opens the Calculator in SIP mode', (
    tester,
  ) async {
    useTallView(tester);
    final f = fakes()..s.script = Script.data(emptySips);
    final container = await pumpHome(tester, extra: overridesFor(f));
    container
        .read(calculatorModeProvider.notifier)
        .select(CalculatorMode.lumpsum);

    await tester.tap(find.byKey(AppKeys.homeSipsEmptyAction));
    await tester.pumpAndSettle();

    expect(tester.widget<NavigationBar>(bottomNav).selectedIndex, 2);
    expect(find.byType(CalculatorScreen), findsOneWidget);
    expect(container.read(calculatorModeProvider), CalculatorMode.sip);
    final toggle = tester.widget<SegmentedButton<CalculatorMode>>(
      find.byType(SegmentedButton<CalculatorMode>),
    );
    expect(toggle.selected, {CalculatorMode.sip});
    await tearDownApp(tester);
  });

  testWidgets('HOM-16: pull-to-refresh reloads all three sections', (
    tester,
  ) async {
    final f = fakes();
    await pumpHome(tester, extra: overridesFor(f));
    expect((f.p.calls, f.s.calls, f.t.calls), (1, 1, 1));

    await tester.fling(
      find.byKey(AppKeys.homeList),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect((f.p.calls, f.s.calls, f.t.calls), (2, 2, 2));
    await tearDownApp(tester);
  });

  testWidgets('logout asks first; Cancel keeps the user signed in', (
    tester,
  ) async {
    final container = await pumpHome(tester, extra: overridesFor(fakes()));

    await tester.tap(find.byKey(AppKeys.logout));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logoutTitle), findsOneWidget);
    expect(find.text(AppStrings.logoutMessage), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.logoutCancel));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logoutTitle), findsNothing);
    expect(container.read(sessionControllerProvider), isA<Authenticated>());
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.logoutConfirm));
    await tester.pumpAndSettle();
    expect(container.read(sessionControllerProvider), isA<Unauthenticated>());
    await tearDownApp(tester);
  });

  testWidgets('switching tabs does not refetch Home', (tester) async {
    final f = fakes();
    await pumpHome(tester, extra: overridesFor(f));
    await tester.tap(find.byKey(AppKeys.tab('portfolio')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.tab('home')));
    await tester.pumpAndSettle();
    expect((f.p.calls, f.s.calls, f.t.calls), (1, 1, 1));
    await tearDownApp(tester);
  });

  testWidgets('HOM-04: View Portfolio switches to the Portfolio tab', (
    tester,
  ) async {
    useTallView(tester);
    await pumpHome(tester);
    await tester.tap(find.byKey(AppKeys.homeViewPortfolio));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(bottomNav).selectedIndex, 1);
    expect(find.byType(PortfolioScreen), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('HOM-13: View All and a row open screens inside the Home tab', (
    tester,
  ) async {
    useTallView(tester);
    await pumpHome(tester);

    await tester.tap(find.byKey(AppKeys.transactionRow('TXN26111801')));
    await tester.pumpAndSettle();
    final details = tester.widget<TransactionDetailsScreen>(
      find.byType(TransactionDetailsScreen),
    );
    expect(details.transactionId, 'TXN26111801');
    expect(tester.widget<NavigationBar>(bottomNav).selectedIndex, 0);

    // Back returns to Home (Details was pushed on top of it).
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(TransactionHistoryScreen), findsNothing);

    await tester.tap(find.byKey(AppKeys.homeViewTransactions));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionHistoryScreen), findsOneWidget);
    expect(bottomNav, findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('HOM-06: each quick action says "Coming soon"', (tester) async {
    useTallView(tester);
    await pumpHome(tester);
    for (final (name, label) in [
      ('invest', AppStrings.actionInvest),
      ('redeem', AppStrings.actionRedeem),
      ('startSip', AppStrings.actionStartSip),
      ('statements', AppStrings.actionStatements),
    ]) {
      await tester.tap(find.byKey(AppKeys.quickAction(name)));
      await tester.pump();
      expect(find.text(AppStrings.comingSoon(label)), findsOneWidget);
    }
    await tearDownApp(tester);
  });

  testWidgets('HOM-05: the eye toggle masks and reveals amounts', (
    tester,
  ) async {
    useTallView(tester);
    await pumpHome(tester);
    final current = find.text(Fmt.money(510279.27));
    expect(current, findsOneWidget);

    await tester.tap(find.byKey(AppKeys.homePrivacyToggle));
    await tester.pump();
    expect(current, findsNothing);
    expect(find.text(AppStrings.maskedAmount), findsNWidgets(3));

    await tester.tap(find.byKey(AppKeys.homePrivacyToggle));
    await tester.pump();
    expect(current, findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('HOM-07: an unknown category renders with its API label', (
    tester,
  ) async {
    useTallView(tester);
    final f = fakes();
    await pumpHome(tester, extra: overridesFor(f));
    expect(find.text('Gold ETF'), findsOneWidget);
    expect(find.text('36.61%'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('HOM-11: due-soon badge and the SIP details sheet', (
    tester,
  ) async {
    useTallView(tester);
    final f = fakes()
      ..s.script = Script.data(
        sampleSips(
          sips: [
            sampleSip(id: 'SOON', next: DateTime(2026, 12, 5)),
            sampleSip(id: 'LATER', next: DateTime(2026, 12, 20)),
          ],
        ),
      );
    await pumpHome(tester, extra: overridesFor(f));

    final dueSoon = find.text(AppStrings.dueSoon.toUpperCase());
    expect(
      find.descendant(
        of: find.byKey(AppKeys.sipCard('SOON')),
        matching: dueSoon,
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.sipCard('LATER')),
        matching: dueSoon,
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(AppKeys.sipCard('SOON')));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.sipDetailsSheet), findsOneWidget);
    expect(find.text(AppStrings.instalmentsProgress(17, 36)), findsOneWidget);
    expect(find.text(Fmt.date(DateTime(2028, 5, 5))), findsOneWidget);
    await tearDownApp(tester);
  });

  for (final size in const [Size(360, 640), Size(430, 932)]) {
    testWidgets('layout fits ${size.width.toInt()}x${size.height.toInt()} '
        'at text scale 1.3', (tester) async {
      tester.view
        ..physicalSize = size * 3
        ..devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpHome(tester);
      final list = find
          .descendant(
            of: find.byKey(AppKeys.homeList),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.byKey(AppKeys.transactionRow('TXN26111801')),
        200,
        scrollable: list,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tearDownApp(tester);
    });
  }
}
