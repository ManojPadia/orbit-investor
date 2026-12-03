import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/shell/app_shell.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';
import 'package:orbit_investor/core/presentation/theme/app_text_styles.dart';
import 'package:orbit_investor/core/presentation/widgets/common_widgets.dart';
import 'package:orbit_investor/core/presentation/widgets/state_views.dart';
import 'package:orbit_investor/features/auth/domain/entities/session.dart';
import 'package:orbit_investor/features/portfolio/presentation/widgets/holding_card.dart';

import '../helpers/test_overrides.dart';

/// The brief's "offline storage behaviour" demo: load once online, lose the
/// network, relaunch, and the last data is still there, marked as offline.
void main() {
  late InMemorySecureStore secure;
  late InMemoryCacheStore cache;
  late Session session;

  setUp(() {
    secure = InMemorySecureStore();
    cache = InMemoryCacheStore();
    session = demoSession();
  });

  Future<void> launch(WidgetTester tester, {required bool online}) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: testOverrides(
          secureStore: secure,
          cache: cache,
          initialSession: session,
          online: online,
        ),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Disposes the ProviderScope: the app is "killed".
  Future<void> kill(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  Future<void> openTab(WidgetTester tester, AppTab tab) async {
    await tester.tap(find.byKey(AppKeys.tab(tab.name)));
    await tester.pumpAndSettle();
  }

  void useTallView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1290, 9000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('relaunching offline shows the cached data with a banner', (
    tester,
  ) async {
    useTallView(tester);
    await launch(tester, online: true);
    expect(find.byType(OfflineBanner), findsNothing);
    await openTab(tester, AppTab.portfolio);
    expect(find.byType(HoldingCard), findsWidgets);
    expect(cache.entries, isNotEmpty);
    await kill(tester);

    await launch(tester, online: false);
    // Home: every section from the cache, one banner, no error views.
    expect(find.text(AppStrings.greeting('Demo Investor')), findsOneWidget);
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
    expect(find.byKey(AppKeys.homeAllocationChart), findsOneWidget);

    await openTab(tester, AppTab.portfolio);
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(HoldingCard), findsWidgets);
    await kill(tester);
  });

  testWidgets('offline with nothing cached shows the error and Retry', (
    tester,
  ) async {
    useTallView(tester);
    await launch(tester, online: false);

    expect(find.byType(OfflineBanner), findsNothing);
    expect(find.text(AppStrings.errorNoInternet), findsWidgets);
    expect(find.text(AppStrings.retry), findsWidgets);
    await kill(tester);
  });

  testWidgets('after logout nothing is left to show offline', (tester) async {
    useTallView(tester);
    await launch(tester, online: true);
    expect(cache.entries, isNotEmpty);

    await tester.tap(find.byKey(AppKeys.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.logoutConfirm));
    await tester.pumpAndSettle();
    expect(cache.entries, isEmpty);
    expect(secure.values[SecureKeys.sessionToken], isNull);
    await kill(tester);
  });

  testWidgets('demo: developer settings on Home switch to offline, and '
      'pull-to-refresh falls back to the cached data', (tester) async {
    await launch(tester, online: true);
    expect(find.byType(OfflineBanner), findsNothing);

    await tester.longPress(find.byKey(AppKeys.homeGreeting));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.devTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.devFailureNoInternet));
    await tester.pumpAndSettle();
    // The selected chip's label stays readable (white on navy).
    expect(
      tester.widget<Text>(find.text(AppStrings.devFailureNoInternet)).style,
      AppTextStyles.chipSelected,
    );
    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(AppKeys.homeList),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
    // Still signed in, cache intact.
    expect(cache.entries, isNotEmpty);
    await kill(tester);
  });
}
