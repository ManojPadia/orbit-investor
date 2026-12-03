import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/route_not_found_screen.dart';
import 'package:orbit_investor/app/router.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/features/home/presentation/screens/home_screen.dart';

import '../helpers/test_overrides.dart';

void main() {
  testWidgets('an unknown location shows a friendly page, never raw error text',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(initialSession: demoSession()),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(OrbitApp)),
    );
    container.read(routerProvider).go('/no/such/page');
    await tester.pumpAndSettle();

    expect(find.byType(RouteNotFoundScreen), findsOneWidget);
    expect(find.text(AppStrings.pageNotFound), findsOneWidget);
    expect(find.textContaining('GoException'), findsNothing);
    expect(find.textContaining('no route'), findsNothing);

    await tester.tap(find.byKey(AppKeys.routeNotFoundHome));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
