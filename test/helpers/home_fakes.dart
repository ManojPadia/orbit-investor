import 'dart:async';

import 'package:orbit_investor/core/enums/api_enums.dart';
import 'package:orbit_investor/core/network/cached_fetch.dart';
import 'package:orbit_investor/features/portfolio/data/portfolio_repository.dart';
import 'package:orbit_investor/features/portfolio/domain/portfolio_summary.dart';
import 'package:orbit_investor/features/sips/data/sip_repository.dart';
import 'package:orbit_investor/features/sips/domain/sip.dart';
import 'package:orbit_investor/features/transactions/data/transaction_repository.dart';
import 'package:orbit_investor/features/transactions/domain/transaction.dart';

/// A scripted response: data, an error, or a [Completer] the test controls.
class Script<T> {
  Script.data(T value) : _next = (() async => Fetched(value));
  Script.error(Object error) : _next = (() async => throw error);
  Script.pending(Completer<Fetched<T>> completer)
    : _next = (() => completer.future);

  final Future<Fetched<T>> Function() _next;
}

class FakePortfolioRepository implements PortfolioRepository {
  FakePortfolioRepository(this.script);
  Script<PortfolioSummary> script;
  int calls = 0;

  @override
  Future<Fetched<PortfolioSummary>> fetchSummary() {
    calls++;
    return script._next();
  }
}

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
  FakeTransactionRepository(this.script);
  Script<TransactionPage> script;
  int calls = 0;
  final requested = <({int page, int pageSize})>[];

  @override
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
  }) {
    calls++;
    requested.add((page: page, pageSize: pageSize));
    return script._next();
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

TransactionSummary sampleTransaction(String id) => TransactionSummary(
  transactionId: id,
  schemeCode: 'S101',
  schemeName: 'Orbit Large Cap Fund - Direct Plan - Growth',
  folioNumber: '1023456789',
  type: TransactionType.sip,
  date: DateTime(2026, 11, 15),
  amount: 5000,
  status: TransactionStatus.success,
);

TransactionPage samplePage({int count = 5}) => TransactionPage(
  items: [for (var i = 0; i < count; i++) sampleTransaction('TXN$i')],
  page: 1,
  pageSize: 5,
  totalItems: count,
  hasMore: false,
);
