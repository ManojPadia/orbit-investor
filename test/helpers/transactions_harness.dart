import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:orbit_investor/app/routes.dart';
import 'package:orbit_investor/core/presentation/theme/app_theme.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/features/auth/presentation/providers/session_controller.dart';
import 'package:orbit_investor/features/transactions/di.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_details_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_history_screen.dart';

import 'home_fakes.dart';
import 'test_overrides.dart';

/// What the copy and share buttons sent to the platform.
class PlatformCalls {
  final copied = <String>[];
  final shared = <String>[];
}

/// History and Details on the same paths as the app, with a fake repository
/// and fake clipboard / share sheet. Starts at [location].
Future<PlatformCalls> pumpTransactions(
  WidgetTester tester,
  FakeTransactionRepository repo, {
  String location = Routes.transactions,
  bool settle = true,
}) async {
  final calls = PlatformCalls();
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const Scaffold(),
        routes: [
          GoRoute(
            path: 'transactions',
            builder: (context, state) => const TransactionHistoryScreen(),
            routes: [
              GoRoute(
                path: ':transactionId',
                builder: (context, state) => TransactionDetailsScreen(
                  transactionId: state.pathParameters['transactionId']!,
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
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        currentSessionProvider.overrideWithValue(demoSession()),
        transactionRepositoryProvider.overrideWithValue(repo),
        copyToClipboardProvider.overrideWithValue(
          (text) async => calls.copied.add(text),
        ),
        shareTextProvider.overrideWithValue(
          (text) async => calls.shared.add(text),
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return calls;
}

/// A tall window, so a whole details screen is built without scrolling.
void useTallView(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1290, 9000)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A phone-sized window at a large text scale (COM layout rule).
void usePhoneView(WidgetTester tester, Size size, {double textScale = 1.3}) {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
