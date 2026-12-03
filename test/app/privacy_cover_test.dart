import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/features/home/presentation/screens/home_screen.dart';

import '../helpers/test_overrides.dart';

void main() {
  testWidgets('the app is covered whenever it leaves the foreground',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(initialSession: demoSession()),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    final cover = find.byKey(AppKeys.privacyCover);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(cover, findsNothing);

    // The app switcher snapshot is taken as the app goes inactive.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(cover, findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(cover, findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(cover, findsNothing);
  });
}
