import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/constants/app_constants.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/domain/fetched.dart';
import 'package:orbit_investor/core/presentation/failure_messages.dart';
import 'package:orbit_investor/core/presentation/format/formatters.dart';
import 'package:orbit_investor/core/presentation/theme/app_colors.dart';
import 'package:orbit_investor/core/presentation/widgets/common_widgets.dart';
import 'package:orbit_investor/core/presentation/widgets/state_views.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_details.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_filter.dart';
import 'package:orbit_investor/features/transactions/presentation/screens/transaction_details_screen.dart';
import 'package:orbit_investor/features/transactions/presentation/widgets/transaction_row.dart';

import '../../../helpers/home_fakes.dart';
import '../../../helpers/transactions_harness.dart';

const _size = AppConstants.transactionPageSize;

TransactionPage _page(int page, {bool hasMore = true, int count = _size}) =>
    samplePage(
      count: count,
      page: page,
      pageSize: _size,
      hasMore: hasMore,
      prefix: 'P${page}_',
    );

void main() {
  late FakeTransactionRepository repo;

  final list = find.byKey(AppKeys.transactionsList);
  Finder scrollable() =>
      find.descendant(of: list, matching: find.byType(Scrollable)).first;
  Future<void> scrollTo(WidgetTester tester, Finder target) =>
      tester.scrollUntilVisible(target, 300, scrollable: scrollable());

  setUp(() {
    repo = FakeTransactionRepository(Script.data(_page(1)))
      ..pageScripts[2] = Script.data(_page(2))
      ..pageScripts[3] = Script.data(_page(3, hasMore: false, count: 3));
  });

  testWidgets('TXN-01: shared rows, newest first; one page ends the list', (
    tester,
  ) async {
    repo.script = Script.data(_page(1, count: 3, hasMore: false));
    await pumpTransactions(tester, repo);

    final rows = tester.widgetList<TransactionRow>(find.byType(TransactionRow));
    expect(rows.map((r) => r.transaction.transactionId), [
      'P1_0',
      'P1_1',
      'P1_2',
    ]);
    expect(find.byKey(AppKeys.transactionsEndOfList), findsOneWidget);
    expect(find.text(AppStrings.endOfList), findsOneWidget);
    expect(find.byKey(AppKeys.transactionsLoadingMore), findsNothing);
    expect(repo.requested, [(page: 1, pageSize: 10)]);
  });

  testWidgets('TXN-02: nearing the end loads the next page once, with a '
      'loader, until the last page', (tester) async {
    final pending = Completer<Fetched<TransactionPage>>();
    repo.pageScripts[2] = Script.pending(pending);
    // The loader spins until page 2 answers, so pump frames, not settle.
    await pumpTransactions(tester, repo, settle: false);
    await tester.pump();
    await tester.pump();

    await scrollTo(tester, find.byKey(AppKeys.transactionsLoadingMore));
    await tester.pump();
    expect(find.byKey(AppKeys.transactionsLoadingMore), findsOneWidget);
    // Many rebuilds while the page is in flight, but a single request.
    expect(repo.requested.map((r) => r.page), [1, 2]);

    pending.complete(Fetched(_page(2)));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(AppKeys.transactionsEndOfList));
    await tester.pumpAndSettle();

    expect(repo.requested.map((r) => r.page), [1, 2, 3]);
    expect(find.byKey(AppKeys.transactionRow('P3_2')), findsOneWidget);
    expect(find.byKey(AppKeys.transactionsLoadingMore), findsNothing);
  });

  testWidgets('TXN-03: a later page failure keeps the rows and shows an '
      'inline Retry', (tester) async {
    repo.pageScripts[2] = Script.error(const ServerFailure(503));
    await pumpTransactions(tester, repo);

    final retry = find.byKey(AppKeys.transactionsPageRetry);
    await scrollTo(tester, retry);
    await tester.pumpAndSettle();
    expect(find.byType(TransactionRow), findsWidgets);
    expect(
      find.descendant(
        of: retry,
        matching: find.text(const ServerFailure(503).userMessage),
      ),
      findsOneWidget,
    );
    expect(find.text(AppStrings.retry), findsOneWidget);

    repo.pageScripts[2] = Script.data(_page(2, hasMore: false));
    await tester.tap(
      find.descendant(of: retry, matching: find.text(AppStrings.retry)),
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(AppKeys.transactionsEndOfList));
    expect(find.byKey(AppKeys.transactionRow('P2_9')), findsOneWidget);
    expect(retry, findsNothing);
  });

  testWidgets(
    'TXN-03: a first-page failure is a full-screen error with Retry',
    (tester) async {
      repo.script = Script.error(const NoInternetFailure());
      await pumpTransactions(tester, repo);

      expect(find.byType(ErrorView), findsOneWidget);
      expect(
        find.text(const NoInternetFailure().userMessage),
        findsOneWidget,
      );
      expect(find.byType(TransactionRow), findsNothing);

      repo.script = Script.data(_page(1, count: 2, hasMore: false));
      await tester.tap(find.text(AppStrings.retry));
      await tester.pump();
      expect(find.byType(LoadingView), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(TransactionRow), findsNWidgets(2));
    },
  );

  testWidgets('TXN-04: empty state, and pull-to-refresh goes back to page 1', (
    tester,
  ) async {
    repo.script = Script.data(_page(1, count: 0, hasMore: false));
    await pumpTransactions(tester, repo);
    expect(find.text(AppStrings.noTransactions), findsOneWidget);
    expect(find.byKey(AppKeys.transactionsClearFilters), findsNothing);

    repo.script = Script.data(_page(1));
    await tester.fling(
      find.text(AppStrings.noTransactions),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    // Page 1 again (page 2 may follow, depending on how much fits).
    expect(repo.requested.take(2).map((r) => r.page), [1, 1]);
    expect(find.byType(TransactionRow), findsWidgets);

    await tester.fling(list, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(repo.requested.where((r) => r.page == 1), hasLength(3));
  });

  testWidgets('TXN-05: chips filter on the server and reset to page 1', (
    tester,
  ) async {
    await pumpTransactions(tester, repo);

    /// Taps [chip]; returns the first request it caused.
    Future<({int page, TransactionFilter filter})> tapChip(Key chip) async {
      final before = repo.requested.length;
      await tester.tap(find.byKey(chip));
      await tester.pumpAndSettle();
      return (page: repo.requested[before].page, filter: repo.filters[before]);
    }

    var first = await tapChip(AppKeys.typeFilter(TransactionType.sip.name));
    expect(first.page, 1);
    expect(first.filter, const TransactionFilter(type: TransactionType.sip));

    first = await tapChip(AppKeys.statusFilter(TransactionStatus.failed.name));
    expect(first.page, 1);
    expect(
      first.filter,
      const TransactionFilter(
        type: TransactionType.sip,
        status: TransactionStatus.failed,
      ),
    );
    final chip = tester.widget<ChoiceChip>(
      find.byKey(AppKeys.statusFilter(TransactionStatus.failed.name)),
    );
    expect(chip.selected, isTrue);

    // Readable labels in both states (navy chip, white text; white chip,
    // dark text). A theme-level state style once left unselected ones blank.
    Color? labelColor(Key chip) => tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.byKey(chip),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.color;
    expect(
      labelColor(AppKeys.statusFilter(TransactionStatus.failed.name)),
      AppColors.onNavy,
    );
    expect(
      labelColor(AppKeys.statusFilter(TransactionStatus.pending.name)),
      AppColors.textPrimary,
    );

    first = await tapChip(AppKeys.typeFilter('all'));
    expect(first.page, 1);
    expect(first.filter.type, isNull);
  });

  testWidgets('TXN-05: no matches offers to clear the filters', (tester) async {
    await pumpTransactions(tester, repo);
    repo.script = Script.data(_page(1, count: 0, hasMore: false));

    await tester.tap(
      find.byKey(AppKeys.statusFilter(TransactionStatus.pending.name)),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noFilteredTransactions), findsOneWidget);

    repo.script = Script.data(_page(1, count: 2, hasMore: false));
    await tester.tap(find.byKey(AppKeys.transactionsClearFilters));
    await tester.pumpAndSettle();
    expect(repo.filters.last, TransactionFilter.none);
    expect(find.byType(TransactionRow), findsNWidgets(2));
    final all = tester.widget<ChoiceChip>(
      find.byKey(AppKeys.statusFilter('all')),
    );
    expect(all.selected, isTrue);
  });

  testWidgets('offline pages show the saved-data banner', (tester) async {
    repo.script = Script.cached(
      _page(1, count: 2, hasMore: false),
      DateTime(2026, 11, 20, 9),
    );
    await pumpTransactions(tester, repo);
    expect(find.byType(OfflineBanner), findsOneWidget);
  });

  testWidgets('TXD-01: a row opens Details, which shows the row while it '
      'fetches the full record', (tester) async {
    final pending = Completer<Fetched<TransactionDetails>>();
    repo
      ..script = Script.data(_page(1, count: 2, hasMore: false))
      ..detailsScript = Script.pending(pending);
    await pumpTransactions(tester, repo);

    await tester.tap(find.byKey(AppKeys.transactionRow('P1_0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);
    expect(find.text(Fmt.money(5000)), findsOneWidget);
    expect(find.byType(SkeletonBlock), findsOneWidget);
    expect(repo.detailsRequested, ['P1_0']);

    pending.complete(Fetched(sampleDetails(id: 'P1_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.transactionDetailsBody), findsOneWidget);
    expect(find.text('P1_0'), findsOneWidget);
  });

  for (final size in const [Size(360, 640), Size(430, 932)]) {
    testWidgets('layout fits ${size.width.toInt()}x${size.height.toInt()} '
        'at text scale 1.3', (tester) async {
      usePhoneView(tester, size);
      await pumpTransactions(tester, repo);
      await scrollTo(tester, find.byKey(AppKeys.transactionsEndOfList));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
