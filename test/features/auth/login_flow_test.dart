import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/router.dart';
import 'package:orbit_investor/app/shell/app_shell.dart';
import 'package:orbit_investor/core/network/mock/mock_server_config.dart';
import 'package:orbit_investor/core/storage/secure_store.dart';
import 'package:orbit_investor/features/auth/application/session_controller.dart';
import 'package:orbit_investor/features/auth/presentation/login_screen.dart';
import 'package:orbit_investor/features/home/presentation/home_screen.dart';

import '../../helpers/test_overrides.dart';

void main() {
  final username = find.byKey(const Key('login_username'));
  final password = find.byKey(const Key('login_password'));
  final submit = find.byKey(const Key('login_submit'));

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    InMemorySecureStore? secure,
    MockServerConfig? config,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(secureStore: secure, serverConfig: config),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(LoginScreen)));
  }

  /// Disposes the ProviderScope so the session-expiry timer is cancelled.
  Future<void> tearDownApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  testWidgets('shows validation messages and sends nothing', (tester) async {
    await pumpApp(tester);

    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Please enter your username'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(username, 'ab');
    await tester.enterText(password, 'short');
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Username must be 4–30 characters'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);

    await tester.enterText(username, 'demo-investor');
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Username can contain only letters, numbers, . and _'),
        findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('password is obscured by default and can be revealed', (tester) async {
    await pumpApp(tester);
    TextField field() => tester.widget<TextField>(
          find.descendant(of: password, matching: find.byType(TextField)),
        );

    expect(field().obscureText, isTrue);
    expect(field().autocorrect, isFalse);
    expect(field().enableSuggestions, isFalse);

    await tester.tap(find.byKey(const Key('login_toggle_password')));
    await tester.pump();
    expect(field().obscureText, isFalse);
    await tearDownApp(tester);
  });

  testWidgets('wrong password: banner, username kept, password cleared',
      (tester) async {
    await pumpApp(tester);
    await tester.enterText(username, 'demo.investor');
    await tester.enterText(password, 'Wrong@1234');
    await tester.tap(submit);
    await tester.pump();

    // Loading: button shows a spinner and inputs are disabled.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.pumpAndSettle();
    expect(find.text('Invalid username or password'), findsOneWidget);
    expect(find.text('demo.investor'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: password, matching: find.byType(TextField)),
          )
          .controller!
          .text,
      isEmpty,
    );
    await tearDownApp(tester);
  });

  testWidgets('no internet shows a friendly message', (tester) async {
    await pumpApp(
      tester,
      config: const MockServerConfig(
        latency: Duration(milliseconds: 100),
        failure: SimulatedFailure.noInternet,
      ),
    );
    await tester.enterText(username, 'demo.investor');
    await tester.enterText(password, 'Demo@1234');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      find.text('No internet connection. Check your connection and try again.'),
      findsOneWidget,
    );
    await tearDownApp(tester);
  });

  testWidgets('success replaces the stack with the Home tab; logout returns to login',
      (tester) async {
    final secure = InMemorySecureStore();
    final container = await pumpApp(tester, secure: secure);

    await tester.enterText(username, ' demo.investor ');
    await tester.enterText(password, 'Demo@1234');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Hello, Demo Investor'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    // Lands on the Home tab of the signed-in shell.
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AppShell), findsOneWidget);
    // LGN-07: Login is not underneath Home.
    expect(container.read(routerProvider).canPop(), isFalse);
    expect(secure.values[SecureKeys.sessionToken], isNotNull);

    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(secure.values[SecureKeys.sessionToken], isNull);
    await tearDownApp(tester);
  });

  testWidgets('session expiry signs out and explains why', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(initialSession: demoSession()),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hello, Demo Investor'), findsOneWidget);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    await container.read(sessionControllerProvider.notifier).expire();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Your session has expired. Please log in again.'),
        findsOneWidget);
    expect(GoRouter.of(tester.element(find.byType(LoginScreen))).canPop(), isFalse);
    await tearDownApp(tester);
  });
}
