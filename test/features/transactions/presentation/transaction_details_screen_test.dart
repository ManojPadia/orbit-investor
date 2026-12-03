import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/routes.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/presentation/enum_labels.dart';
import 'package:orbit_investor/core/presentation/failure_messages.dart';
import 'package:orbit_investor/core/presentation/format/formatters.dart';
import 'package:orbit_investor/core/presentation/widgets/state_views.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_details.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_details_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_history_screen.dart';

import '../../../helpers/home_fakes.dart';
import '../../../helpers/transactions_harness.dart';

const _id = 'TXN26111604';

/// A PENDING purchase: no NAV, NAV date or units yet, no SIP fields.
TransactionDetails _pending() => TransactionDetails(
  transactionId: 'TXN26111801',
  schemeName: 'Orbit Short Duration Fund - Direct Plan - Growth',
  category: AssetCategory.debt,
  folioNumber: '2034567891',
  type: TransactionType.purchase,
  date: DateTime(2026, 11, 18),
  status: TransactionStatus.pending,
  statusMessage: 'Payment received.',
  amount: 25000,
  charges: const TransactionCharges(
    stampDuty: 1.25,
    stt: 0,
    exitLoad: 0,
    totalCharges: 1.25,
  ),
  netAmount: 24998.75,
);

/// A FAILED purchase with its reason and a net amount of 0.
TransactionDetails _failed() => TransactionDetails(
  transactionId: 'TXN26101502',
  schemeName: 'Orbit Flexi Cap Fund - Direct Plan - Growth',
  category: AssetCategory.equity,
  folioNumber: '1023456789',
  type: TransactionType.purchase,
  date: DateTime(2026, 10, 15),
  status: TransactionStatus.failed,
  amount: 10000,
  netAmount: 0,
  failureReason: 'Payment declined by the bank.',
);

void main() {
  late FakeTransactionRepository repo;
  Finder text(String value) => find.text(value);

  setUp(() {
    repo = FakeTransactionRepository(
      Script.data(samplePage(count: 2)),
      detailsScript: Script.data(sampleDetails()),
    );
  });

  Future<PlatformCalls> open(WidgetTester tester, [String id = _id]) =>
      pumpTransactions(tester, repo, location: Routes.transactionDetails(id));

  testWidgets('TXD-02: every field of a successful SIP', (tester) async {
    useTallView(tester);
    await open(tester);

    expect(repo.detailsRequested, [_id]);
    // Header: amount, status badge, status message.
    expect(text(Fmt.money(5000)), findsOneWidget);
    expect(text(TransactionStatus.success.label.toUpperCase()), findsOneWidget);
    expect(text('Units allotted successfully.'), findsOneWidget);
    // Scheme.
    expect(text('Orbit Large Cap Fund - Direct Plan - Growth'), findsOneWidget);
    expect(text('Equity'), findsOneWidget);
    // Transaction.
    expect(text(_id), findsOneWidget);
    expect(text(Fmt.date(DateTime(2026, 11, 16))), findsNWidgets(2));
    expect(text('1023456789'), findsOneWidget);
    expect(text('SIP000781'), findsOneWidget);
    expect(text('35'), findsOneWidget);
    // Allotment.
    expect(text(Fmt.nav(101.88)), findsOneWidget);
    expect(text(Fmt.units(49.075)), findsOneWidget);
    expect(text(AppStrings.awaitingAllotment), findsNothing);
    // TXD-04: charges and net amount exactly as sent.
    expect(text(AppStrings.stampDuty), findsOneWidget);
    expect(text(Fmt.money(0.25)), findsNWidgets(2));
    expect(text(Fmt.money(0)), findsNWidgets(2));
    expect(text(Fmt.money(4999.75)), findsOneWidget);
    // Payment.
    expect(text(PaymentMode.mandate.label), findsOneWidget);
    expect(text('HDFC Bank'), findsOneWidget);
    expect(text('XXXXXX4521'), findsOneWidget);
    // TXD-06 timeline.
    expect(find.byKey(AppKeys.transactionStatusTimeline), findsOneWidget);
    expect(text('Order placed'), findsOneWidget);
    expect(text('Units allotted'), findsOneWidget);
    expect(find.byKey(AppKeys.transactionFailureBox), findsNothing);
  });

  testWidgets('TXD-03: PENDING shows "Awaiting allotment" and hides SIP rows', (
    tester,
  ) async {
    useTallView(tester);
    repo.detailsScript = Script.data(_pending());
    await open(tester, 'TXN26111801');

    expect(text(AppStrings.awaitingAllotment), findsOneWidget);
    expect(text(AppStrings.nav), findsNothing);
    expect(text(AppStrings.units), findsNothing);
    expect(text(AppStrings.sipId), findsNothing);
    expect(text(AppStrings.instalmentNumber), findsNothing);
    expect(text(Fmt.money(24998.75)), findsOneWidget);
    // No payment fields and no history: those cards are hidden entirely.
    expect(text(AppStrings.detailsPaymentSection), findsNothing);
    expect(find.byKey(AppKeys.transactionStatusTimeline), findsNothing);
  });

  testWidgets('TXD-03: FAILED shows the reason in an error box', (
    tester,
  ) async {
    useTallView(tester);
    repo.detailsScript = Script.data(_failed());
    await open(tester, 'TXN26101502');

    final box = find.byKey(AppKeys.transactionFailureBox);
    expect(box, findsOneWidget);
    expect(
      find.descendant(of: box, matching: text('Payment declined by the bank.')),
      findsOneWidget,
    );
    expect(text(AppStrings.awaitingAllotment), findsNothing);
    expect(text(AppStrings.detailsAllotmentSection), findsNothing);
    expect(text(AppStrings.netAmount), findsOneWidget);
    expect(text(Fmt.money(0)), findsOneWidget);
  });

  testWidgets('TXD-05: an unknown id says so and offers a way back', (
    tester,
  ) async {
    repo.detailsScript = Script.error(const NotFoundFailure());
    await open(tester, 'NOPE');

    expect(text(AppStrings.transactionNotFound), findsOneWidget);
    expect(text(AppStrings.retry), findsNothing);

    await tester.tap(find.byKey(AppKeys.transactionNotFoundBack));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailsScreen), findsNothing);
    expect(find.byType(TransactionHistoryScreen), findsOneWidget);
  });

  testWidgets('other failures show Retry, which fetches again', (tester) async {
    repo.detailsScript = Script.error(const ServerFailure(500));
    await open(tester);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(text(const ServerFailure(500).userMessage), findsOneWidget);

    repo.detailsScript = Script.data(sampleDetails());
    await tester.tap(text(AppStrings.retry));
    await tester.pumpAndSettle();
    expect(repo.detailsRequested, [_id, _id]);
    expect(find.byKey(AppKeys.transactionDetailsBody), findsOneWidget);
  });

  testWidgets('TXD-06: copy the ID and share a summary without account data', (
    tester,
  ) async {
    final calls = await open(tester);

    await tester.tap(find.byKey(AppKeys.transactionCopyId));
    await tester.pump();
    expect(calls.copied, [_id]);
    expect(text(AppStrings.transactionIdCopied), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.transactionShare));
    await tester.pump();
    final shared = calls.shared.single;
    expect(shared, contains(_id));
    expect(shared, contains(Fmt.money(5000)));
    expect(shared, isNot(contains('XXXXXX4521')));
    expect(shared, isNot(contains('1023456789')));
  });

  for (final size in const [Size(360, 640), Size(430, 932)]) {
    testWidgets('layout fits ${size.width.toInt()}x${size.height.toInt()} '
        'at text scale 1.3', (tester) async {
      usePhoneView(tester, size);
      await open(tester);
      await tester.scrollUntilVisible(
        find.byKey(AppKeys.transactionStatusTimeline),
        300,
        scrollable: find
            .descendant(
              of: find.byKey(AppKeys.transactionDetailsBody),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
