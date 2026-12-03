import 'dart:async';

import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/domain/fetched.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/holding.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/portfolio_summary.dart';
import 'package:orbit_investor/features/portfolio/domain/entities/scheme_details.dart';
import 'package:orbit_investor/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:orbit_investor/features/sips/domain/entities/sip.dart';
import 'package:orbit_investor/features/sips/domain/repositories/sip_repository.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_details.dart';
import 'package:orbit_investor/features/transactions/domain/entities/transaction_filter.dart';
import 'package:orbit_investor/features/transactions/domain/repositories/transaction_repository.dart';

/// A scripted response: data, an error, or a [Completer] the test controls.
class Script<T> {
  Script.data(T value) : _next = (() async => Fetched(value));
  Script.cached(T value, DateTime savedAt)
    : _next = (() async => Fetched(value, cachedAt: savedAt));
  Script.error(Object error) : _next = (() async => throw error);
  Script.pending(Completer<Fetched<T>> completer)
    : _next = (() => completer.future);

  final Future<Fetched<T>> Function() _next;
}

class FakePortfolioRepository implements PortfolioRepository {
  FakePortfolioRepository(this.script, {this.holdingsScript, this.schemeScript});
  Script<PortfolioSummary> script;
  Script<Holdings>? holdingsScript;
  Script<SchemeDetails>? schemeScript;
  int calls = 0;
  int holdingsCalls = 0;

  /// Every `fetchScheme` request, as `(schemeCode, folioNumber)`.
  final List<(String, String)> schemeRequests = [];

  @override
  Future<Fetched<PortfolioSummary>> fetchSummary() {
    calls++;
    return script._next();
  }

  @override
  Future<Fetched<Holdings>> fetchHoldings() {
    holdingsCalls++;
    return (holdingsScript ?? Script.data(sampleHoldings()))._next();
  }

  @override
  Future<Fetched<SchemeDetails>> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  }) {
    schemeRequests.add((schemeCode, folioNumber));
    final script = schemeScript;
    if (script == null) throw StateError('No scheme script');
    return script._next();
  }
}

Holding sampleHolding({
  String code = 'S101',
  String name = 'Orbit Large Cap Fund',
  String folio = '1023456789',
  AssetCategory category = AssetCategory.equity,
  double current = 1000,
  double returnPercent = 10,
}) => Holding(
  schemeCode: code,
  schemeName: name,
  category: category,
  subCategory: '',
  folioNumber: folio,
  units: 1,
  currentNav: 1,
  navDate: DateTime(2026, 11, 20),
  investedAmount: 900,
  currentValue: current,
  returns: 100,
  absoluteReturnPercent: returnPercent,
  hasActiveSip: false,
);

Holdings sampleHoldings({List<Holding>? holdings}) => Holdings(
  asOnDate: DateTime(2026, 11, 20),
  totals: const PortfolioTotals(
    currentValue: 1000,
    investedAmount: 900,
    returns: 100,
    absoluteReturnPercent: 11.11,
    schemeCount: 1,
    folioCount: 1,
  ),
  holdings: holdings ?? [sampleHolding()],
);

class FakeSipRepository implements SipRepository {
  FakeSipRepository(this.script);
  Script<ActiveSips> script;
  int calls = 0;

  @override
  Future<Fetched<ActiveSips>> fetchActiveSips() {
    calls++;
    return script._next();
  }
}

class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository(this.script, {this.detailsScript});

  /// Answer for any page without its own entry in [pageScripts].
  Script<TransactionPage> script;
  final pageScripts = <int, Script<TransactionPage>>{};
  Script<TransactionDetails>? detailsScript;
  int calls = 0;
  final requested = <({int page, int pageSize})>[];
  final filters = <TransactionFilter>[];
  final detailsRequested = <String>[];

  @override
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
    TransactionFilter filter = TransactionFilter.none,
  }) {
    calls++;
    requested.add((page: page, pageSize: pageSize));
    filters.add(filter);
    return (pageScripts[page] ?? script)._next();
  }

  @override
  Future<Fetched<TransactionDetails>> fetchDetails(String transactionId) {
    detailsRequested.add(transactionId);
    final details = detailsScript;
    if (details == null) throw StateError('No details scripted');
    return details._next();
  }
}

PortfolioSummary sampleSummary({
  List<AllocationSlice>? allocation,
  double returns = 65279.27,
  double percent = 14.67,
}) => PortfolioSummary(
  asOnDate: DateTime(2026, 11, 20),
  currentValue: 510279.27,
  investedAmount: 445000,
  returns: returns,
  absoluteReturnPercent: percent,
  schemeCount: 4,
  folioCount: 2,
  performance: Performance(
    period: '1Y',
    points: [
      PerformancePoint(
        date: DateTime(2026, 9, 20),
        investedAmount: 425000,
        currentValue: 474659.48,
      ),
      PerformancePoint(
        date: DateTime(2026, 10, 20),
        investedAmount: 435000,
        currentValue: 493599.13,
      ),
      PerformancePoint(
        date: DateTime(2026, 11, 20),
        investedAmount: 445000,
        currentValue: 510279.27,
      ),
    ],
  ),
  allocation:
      allocation ??
      const [
        AllocationSlice(
          category: AssetCategory.equity,
          label: 'Equity',
          currentValue: 323468.26,
          percentage: 63.39,
        ),
        AllocationSlice(
          category: AssetCategory.unknown,
          label: 'Gold ETF',
          currentValue: 186811.01,
          percentage: 36.61,
        ),
      ],
);

Sip sampleSip({
  String id = 'SIP1',
  String name = 'Orbit Flexi Cap Fund - Direct Plan - Growth',
  DateTime? next,
}) => Sip(
  sipId: id,
  schemeCode: 'S102',
  schemeName: name,
  folioNumber: '1023456789',
  amount: 3000,
  frequency: SipFrequency.monthly,
  startDate: DateTime(2025, 6, 5),
  endDate: DateTime(2028, 5, 5),
  nextInstalmentDate: next ?? DateTime(2026, 12, 5),
  instalmentsPaid: 17,
  totalInstalments: 36,
);

ActiveSips sampleSips({List<Sip>? sips}) {
  final list = sips ?? [sampleSip()];
  return ActiveSips(
    activeCount: list.length,
    totalMonthlyAmount: 3000,
    sips: list,
  );
}

const emptySips = ActiveSips(activeCount: 0, totalMonthlyAmount: 0, sips: []);

TransactionSummary sampleTransaction(
  String id, {
  TransactionStatus status = TransactionStatus.success,
}) => TransactionSummary(
  transactionId: id,
  schemeCode: 'S101',
  schemeName: 'Orbit Large Cap Fund - Direct Plan - Growth',
  folioNumber: '1023456789',
  type: TransactionType.sip,
  date: DateTime(2026, 11, 15),
  amount: 5000,
  status: status,
);

TransactionPage samplePage({
  int count = 5,
  int page = 1,
  int pageSize = 5,
  bool hasMore = false,
  String prefix = 'TXN',
}) => TransactionPage(
  items: [for (var i = 0; i < count; i++) sampleTransaction('$prefix$i')],
  page: page,
  pageSize: pageSize,
  totalItems: count,
  hasMore: hasMore,
);

/// A SUCCESS SIP transaction with every field, as in brief 5.6.
TransactionDetails sampleDetails({
  String id = 'TXN26111604',
  TransactionStatus status = TransactionStatus.success,
}) => TransactionDetails(
  transactionId: id,
  schemeCode: 'S101',
  schemeName: 'Orbit Large Cap Fund - Direct Plan - Growth',
  category: AssetCategory.equity,
  folioNumber: '1023456789',
  type: TransactionType.sip,
  sipId: 'SIP000781',
  instalmentNumber: 35,
  date: DateTime(2026, 11, 16),
  status: status,
  statusMessage: 'Units allotted successfully.',
  amount: 5000,
  nav: 101.88,
  navDate: DateTime(2026, 11, 16),
  units: 49.075,
  charges: const TransactionCharges(
    stampDuty: 0.25,
    stt: 0,
    exitLoad: 0,
    totalCharges: 0.25,
  ),
  netAmount: 4999.75,
  paymentMode: PaymentMode.mandate,
  bankName: 'HDFC Bank',
  maskedAccountNumber: 'XXXXXX4521',
  statusHistory: [
    StatusEvent(label: 'Order placed', timestamp: DateTime(2026, 11, 16, 9)),
    StatusEvent(label: 'Units allotted', timestamp: DateTime(2026, 11, 17, 18)),
  ],
);
