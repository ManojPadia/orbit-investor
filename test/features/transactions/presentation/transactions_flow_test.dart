import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/router.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/data/network/mock/mock_server_config.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_details_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/widgets/transaction_row.dart';

import '../../../helpers/test_overrides.dart';
import '../../../helpers/transactions_harness.dart';

/// The whole stack: router, Dio, interceptors and the mock backend with the
/// real `assets/mock/transactions.json`.
void main() {
  const latency = Duration(milliseconds: 50);

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    MockServerConfig config = const MockServerConfig(latency: latency),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: testOverrides(
          initialSession: demoSession(),
          serverConfig: config,
        ),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(OrbitApp)));
  }

  Future<void> tearDownApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Finder listScrollable() => find
      .descendant(
        of: find.byKey(AppKeys.transactionsList),
        matching: find.byType(Scrollable),
      )
      .first;

  testWidgets('all mock transactions page in, then the list ends', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).go(Routes.transactions);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(AppKeys.transactionsEndOfList),
      400,
      scrollable: listScrollable(),
    );
    await tester.pumpAndSettle();
    // The oldest transaction in the dataset is the last row.
    expect(find.byType(TransactionRow), findsWidgets);
    expect(find.text(AppStrings.endOfList), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('dev toggle: page 2 fails, rows stay, Retry is inline', (
    tester,
  ) async {
    final c = await pumpApp(
      tester,
      config: const MockServerConfig(
        latency: latency,
        failTransactionPagesAfterFirst: true,
      ),
    );
    c.read(routerProvider).go(Routes.transactions);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(AppKeys.transactionsPageRetry),
      400,
      scrollable: listScrollable(),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TransactionRow), findsWidgets);
    await tearDownApp(tester);
  });

  testWidgets('a deep link to an unknown id shows "Transaction not found"', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).go(Routes.transactionDetails('TXN00000000'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);
    expect(find.text(AppStrings.transactionNotFound), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('a real PENDING and a real FAILED transaction', (tester) async {
    useTallView(tester);
    final c = await pumpApp(tester);
    c.read(routerProvider).go(Routes.transactionDetails('TXN26111801'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.awaitingAllotment), findsOneWidget);

    final failed = _firstFailedId();
    c.read(routerProvider).go(Routes.transactionDetails(failed));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.transactionFailureBox), findsOneWidget);
    await tearDownApp(tester);
  });
}

/// The id of the first FAILED transaction in the mock dataset.
String _firstFailedId() {
  final raw = jsonDecode(
    File('assets/mock/transactions.json').readAsStringSync(),
  ) as List<Object?>;
  final failed = raw.whereType<Map<String, Object?>>().firstWhere(
    (t) => t['status'] == 'FAILED',
  );
  return '${failed['transactionId']}';
}
