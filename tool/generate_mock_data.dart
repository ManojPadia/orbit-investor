// Generates the mock backend dataset in assets/mock/.
//
// Run:  dart run tool/generate_mock_data.dart
//
// All data is fictional (Orbit Mutual Fund). The generator derives every total
// from the underlying rows, so scheme codes, folios, SIP IDs, transaction IDs,
// portfolio totals, asset allocation and SIP totals always agree with each
// other.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

const asOnDate = '2026-11-20';
const bankName = 'HDFC Bank';
const maskedAccount = 'XXXXXX4521';

double r2(num v) => (v * 100).roundToDouble() / 100;
double r3(num v) => (v * 1000).roundToDouble() / 1000;
double r4(num v) => (v * 10000).roundToDouble() / 10000;
String d(DateTime t) => t.toIso8601String().substring(0, 10);

/// Monthly dates from 2025-11-20 to 2026-11-20 (13 points).
final List<DateTime> monthlyPoints = List.generate(
  13,
  (i) => DateTime(2025, 11 + i, 20),
);

class Scheme {
  Scheme({
    required this.code,
    required this.name,
    required this.category,
    required this.subCategory,
    required this.riskLevel,
    required this.folio,
    required this.currentNav,
    required this.invested,
    required this.targetValue,
    required this.navCurve,
    required this.benchmark,
    required this.fundManager,
    required this.expenseRatio,
    required this.exitLoad,
    required this.minSip,
    required this.minLumpsum,
  });

  final String code;
  final String name;
  final String category;
  final String subCategory;
  final String riskLevel;
  final String folio;
  final double currentNav;
  final double invested;
  final double targetValue;

  /// NAV relative to today's NAV for each monthly point (oldest first).
  final List<double> navCurve;
  final String benchmark;
  final String fundManager;
  final double expenseRatio;
  final String exitLoad;
  final double minSip;
  final double minLumpsum;

  late final double units = code == 'S101'
      ? 1785.432 // matches the reference response in the brief
      : r3(targetValue / currentNav);
  late final double currentValue = r2(units * currentNav);
  late final double returns = r2(currentValue - invested);
  late final double returnPct = r2(returns / invested * 100);
  late final double averageNav = r4(invested / units);

  late final List<Map<String, Object>> navHistory = [
    for (var i = 0; i < monthlyPoints.length; i++)
      {'date': d(monthlyPoints[i]), 'nav': r4(currentNav * navCurve[i])},
  ];

  /// NAV on an arbitrary date, interpolated from the monthly history.
  double navOn(DateTime date) {
    for (var i = 0; i < monthlyPoints.length - 1; i++) {
      final a = monthlyPoints[i];
      final b = monthlyPoints[i + 1];
      if (!date.isBefore(a) && !date.isAfter(b)) {
        final t = date.difference(a).inDays / b.difference(a).inDays;
        final na = currentNav * navCurve[i];
        final nb = currentNav * navCurve[i + 1];
        return r4(na + (nb - na) * t);
      }
    }
    return r4(currentNav * navCurve.first);
  }
}

final schemes = <Scheme>[
  Scheme(
    code: 'S101',
    name: 'Orbit Large Cap Fund - Direct Plan - Growth',
    category: 'EQUITY',
    subCategory: 'Large Cap',
    riskLevel: 'VERY_HIGH',
    folio: '1023456789',
    currentNav: 102.4567,
    invested: 150000,
    targetValue: 182929.47,
    navCurve: const [
      0.842, 0.861, 0.853, 0.878, 0.869, 0.902, 0.921, 0.915, 0.948, 0.962,
      0.955, 0.987, 1.0,
    ],
    benchmark: 'NIFTY 100 TRI',
    fundManager: 'Neha Kulkarni',
    expenseRatio: 0.68,
    exitLoad: '1% if redeemed within 365 days of allotment; Nil thereafter.',
    minSip: 500,
    minLumpsum: 1000,
  ),
  Scheme(
    code: 'S102',
    name: 'Orbit Flexi Cap Fund - Direct Plan - Growth',
    category: 'EQUITY',
    subCategory: 'Flexi Cap',
    riskLevel: 'VERY_HIGH',
    folio: '1023456789',
    currentNav: 68.2145,
    invested: 120000,
    targetValue: 140538.80,
    navCurve: const [
      0.861, 0.874, 0.866, 0.889, 0.902, 0.893, 0.925, 0.941, 0.932, 0.958,
      0.971, 0.984, 1.0,
    ],
    benchmark: 'NIFTY 500 TRI',
    fundManager: 'Arjun Mehta',
    expenseRatio: 0.74,
    exitLoad: '1% if redeemed within 365 days of allotment; Nil thereafter.',
    minSip: 500,
    minLumpsum: 1000,
  ),
  Scheme(
    code: 'S103',
    name: 'Orbit Short Duration Fund - Direct Plan - Growth',
    category: 'DEBT',
    subCategory: 'Short Duration',
    riskLevel: 'LOW_TO_MODERATE',
    folio: '2034567891',
    currentNav: 31.8842,
    invested: 90000,
    targetValue: 100013.55,
    navCurve: const [
      0.934, 0.939, 0.944, 0.949, 0.954, 0.959, 0.965, 0.970, 0.976, 0.982,
      0.988, 0.994, 1.0,
    ],
    benchmark: 'CRISIL Short Duration Debt A-II Index',
    fundManager: 'Priya Raghavan',
    expenseRatio: 0.32,
    exitLoad: 'Nil',
    minSip: 1000,
    minLumpsum: 5000,
  ),
  Scheme(
    code: 'S104',
    name: 'Orbit Balanced Advantage Fund - Direct Plan - Growth',
    category: 'HYBRID',
    subCategory: 'Dynamic Asset Allocation',
    riskLevel: 'MODERATELY_HIGH',
    folio: '2034567891',
    currentNav: 45.6721,
    invested: 85000,
    targetValue: 86797.47,
    navCurve: const [
      0.901, 0.912, 0.907, 0.921, 0.929, 0.924, 0.941, 0.953, 0.949, 0.967,
      0.976, 0.988, 1.0,
    ],
    benchmark: 'NIFTY 50 Hybrid Composite Debt 50:50 Index',
    fundManager: 'Kavita Iyer',
    expenseRatio: 0.55,
    exitLoad: '1% if redeemed within 365 days of allotment; Nil thereafter.',
    minSip: 500,
    minLumpsum: 1000,
  ),
];

Scheme scheme(String code) => schemes.firstWhere((s) => s.code == code);

// ---------------------------------------------------------------- SIPs

class Sip {
  Sip(this.id, this.schemeCode, this.amount, this.day, this.start, this.end,
      this.next, this.paid, this.total);
  final String id;
  final String schemeCode;
  final double amount;
  final int day;
  final DateTime start;
  final DateTime end;
  final DateTime next;
  final int paid;
  final int total;

  Map<String, Object> toJson() {
    final s = scheme(schemeCode);
    return {
      'sipId': id,
      'schemeCode': schemeCode,
      'schemeName': s.name,
      'folioNumber': s.folio,
      'amount': amount,
      'frequency': 'MONTHLY',
      'startDate': d(start),
      'endDate': d(end),
      'nextInstalmentDate': d(next),
      'instalmentsPaid': paid,
      'totalInstalments': total,
      'status': 'ACTIVE',
    };
  }
}

final sips = <Sip>[
  // Sorted by next instalment date.
  Sip('SIP000845', 'S104', 2000, 25, DateTime(2025, 2, 25),
      DateTime(2030, 1, 25), DateTime(2026, 11, 25), 21, 60),
  // The 5 Nov 2026 instalment failed, so only 17 of 18 are paid.
  Sip('SIP000812', 'S102', 3000, 5, DateTime(2025, 6, 5),
      DateTime(2028, 5, 5), DateTime(2026, 12, 5), 17, 36),
  Sip('SIP000781', 'S101', 5000, 15, DateTime(2024, 1, 15),
      DateTime(2029, 12, 15), DateTime(2026, 12, 15), 35, 72),
];

// --------------------------------------------------------- Transactions

/// Rolls a weekend date forward to Monday, like a real SIP debit.
DateTime businessDay(DateTime t) {
  if (t.weekday == DateTime.saturday) return t.add(const Duration(days: 2));
  if (t.weekday == DateTime.sunday) return t.add(const Duration(days: 1));
  return t;
}

String ts(DateTime day, int h, int m, int s) {
  final t = DateTime(day.year, day.month, day.day, h, m, s);
  return '${t.toIso8601String().substring(0, 19)}+05:30';
}

class TxnSpec {
  TxnSpec({
    required this.date,
    required this.schemeCode,
    required this.type,
    required this.amount,
    this.status = 'SUCCESS',
    this.sipId,
    this.instalment,
    this.paymentMode,
    this.exitLoad = 0,
    this.failureReason,
    this.navOverride,
  });
  final DateTime date;
  final String schemeCode;
  final String type;
  final double amount;
  final String status;
  final String? sipId;
  final int? instalment;
  final String? paymentMode;
  final double exitLoad;
  final String? failureReason;
  final double? navOverride;
}

List<TxnSpec> buildSpecs() {
  final specs = <TxnSpec>[];

  // Monthly SIP instalments, June – November 2026.
  for (final sip in sips) {
    for (var month = 6; month <= 11; month++) {
      final date = businessDay(DateTime(2026, month, sip.day));
      if (date.isAfter(DateTime.parse(asOnDate))) continue;
      final instalment =
          (2026 - sip.start.year) * 12 + month - sip.start.month + 1;
      final failed = sip.id == 'SIP000812' && month == 11;
      specs.add(TxnSpec(
        date: date,
        schemeCode: sip.schemeCode,
        type: 'SIP',
        amount: sip.amount,
        sipId: sip.id,
        instalment: instalment,
        paymentMode: 'MANDATE',
        status: failed ? 'FAILED' : 'SUCCESS',
        failureReason: failed
            ? 'Mandate debit failed: insufficient balance in the linked '
                'bank account. The next instalment will be attempted as '
                'scheduled.'
            : null,
        // Matches the reference transaction details response in the brief.
        navOverride: sip.id == 'SIP000781' && month == 11 ? 101.88 : null,
      ));
    }
  }

  specs.addAll([
    TxnSpec(
      date: DateTime(2026, 11, 18),
      schemeCode: 'S103',
      type: 'PURCHASE',
      amount: 25000,
      status: 'PENDING',
      paymentMode: 'NET_BANKING',
    ),
    TxnSpec(
      date: DateTime(2026, 9, 30),
      schemeCode: 'S104',
      type: 'SWITCH_OUT',
      amount: 15000,
      paymentMode: 'SWITCH',
      exitLoad: 150,
    ),
    TxnSpec(
      date: DateTime(2026, 9, 30),
      schemeCode: 'S103',
      type: 'SWITCH_IN',
      amount: 14850,
      paymentMode: 'SWITCH',
    ),
    TxnSpec(
      date: DateTime(2026, 9, 10),
      schemeCode: 'S101',
      type: 'REDEMPTION',
      amount: 20000,
      paymentMode: 'BANK_TRANSFER',
    ),
    TxnSpec(
      date: DateTime(2026, 8, 18),
      schemeCode: 'S102',
      type: 'PURCHASE',
      amount: 30000,
      paymentMode: 'UPI',
    ),
    TxnSpec(
      date: DateTime(2026, 6, 29),
      schemeCode: 'S103',
      type: 'PURCHASE',
      amount: 40000,
      paymentMode: 'NET_BANKING',
    ),
  ]);

  // Newest first; for equal dates keep a stable order by type.
  specs.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : a.type.compareTo(b.type);
  });
  return specs;
}

Map<String, Object?> buildTxn(TxnSpec spec, String id) {
  final s = scheme(spec.schemeCode);
  final failed = spec.status == 'FAILED';
  final pending = spec.status == 'PENDING';
  final isInflow = const {'PURCHASE', 'SIP', 'SWITCH_IN'}.contains(spec.type);
  final isEquityOriented = s.category != 'DEBT';

  final stampDuty = failed || !isInflow ? 0.0 : r2(spec.amount * 0.00005);
  final stt =
      failed || isInflow || !isEquityOriented ? 0.0 : r2(spec.amount * 0.00001);
  final exitLoad = failed ? 0.0 : spec.exitLoad;
  final totalCharges = r2(stampDuty + stt + exitLoad);
  final netAmount = failed ? 0.0 : r2(spec.amount - totalCharges);

  final allotted = !failed && !pending;
  final nav = allotted ? (spec.navOverride ?? s.navOn(spec.date)) : null;
  final units = nav == null
      ? null
      : r3((isInflow ? netAmount : spec.amount) / nav);
  final allotDay = spec.date.add(const Duration(days: 1));

  final history = <Map<String, String>>[];
  String statusMessage;
  switch (spec.type) {
    case 'REDEMPTION':
      history.addAll([
        {'label': 'Redemption request placed', 'timestamp': ts(spec.date, 11, 2, 41)},
        {'label': 'Units redeemed', 'timestamp': ts(allotDay, 18, 5, 12)},
        {'label': 'Amount credited to bank', 'timestamp': ts(allotDay.add(const Duration(days: 1)), 10, 30, 0)},
      ]);
      statusMessage = 'Redemption amount credited to your bank account.';
    case 'SWITCH_OUT':
    case 'SWITCH_IN':
      history.addAll([
        {'label': 'Switch request placed', 'timestamp': ts(spec.date, 9, 48, 20)},
        {
          'label': spec.type == 'SWITCH_OUT' ? 'Units switched out' : 'Units switched in',
          'timestamp': ts(allotDay, 18, 12, 45),
        },
      ]);
      statusMessage = spec.type == 'SWITCH_OUT'
          ? 'Units switched out successfully.'
          : 'Units switched in successfully.';
    default:
      final sip = spec.type == 'SIP';
      history.add({
        'label': sip ? 'SIP instalment initiated' : 'Order placed',
        'timestamp': ts(spec.date, sip ? 7 : 10, sip ? 0 : 15, sip ? 3 : 32),
      });
      if (failed) {
        history.add({'label': 'Payment failed', 'timestamp': ts(spec.date, 9, 41, 7)});
        statusMessage = 'Transaction failed.';
      } else {
        history.add({
          'label': sip ? 'Mandate debit successful' : 'Payment received',
          'timestamp': ts(spec.date, sip ? 9 : 10, sip ? 41 : 16, sip ? 7 : 2),
        });
        if (pending) {
          statusMessage =
              'Payment received. Units will be allotted at the applicable NAV.';
        } else {
          history.add({'label': 'Units allotted', 'timestamp': ts(allotDay, 18, 20, 5)});
          statusMessage = 'Units allotted successfully.';
        }
      }
  }

  final hasBank = spec.paymentMode != 'SWITCH';
  return {
    'transactionId': id,
    'schemeCode': s.code,
    'schemeName': s.name,
    'category': s.category,
    'folioNumber': s.folio,
    'transactionType': spec.type,
    'sipId': spec.sipId,
    'instalmentNumber': spec.instalment,
    'transactionDate': d(spec.date),
    'status': spec.status,
    'statusMessage': statusMessage,
    'amount': spec.amount,
    'nav': nav,
    'navDate': nav == null ? null : d(spec.date),
    'units': units,
    'charges': {
      'stampDuty': stampDuty,
      'stt': stt,
      'exitLoad': exitLoad,
      'totalCharges': totalCharges,
    },
    'netAmount': netAmount,
    'paymentMode': spec.paymentMode,
    'bankName': hasBank ? bankName : null,
    'maskedAccountNumber': hasBank ? maskedAccount : null,
    'failureReason': spec.failureReason,
    'statusHistory': history,
  };
}

// --------------------------------------------------------------- Main

void main() {
  final out = Directory('assets/mock')..createSync(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');
  void write(String name, Object json) {
    File('${out.path}/$name').writeAsStringSync('${encoder.convert(json)}\n');
    print('wrote assets/mock/$name');
  }

  // Portfolio --------------------------------------------------------------
  final currentValue = r2(schemes.fold<double>(0, (a, s) => a + s.currentValue));
  final invested = r2(schemes.fold<double>(0, (a, s) => a + s.invested));
  final returns = r2(currentValue - invested);
  final summary = {
    'currentValue': currentValue,
    'investedAmount': invested,
    'returns': returns,
    'absoluteReturnPercent': r2(returns / invested * 100),
    'schemeCount': schemes.length,
    'folioCount': schemes.map((s) => s.folio).toSet().length,
  };

  // Asset allocation: percentages rounded to 2 dp, last one absorbs rounding
  // so the total is exactly 100.
  final categories = <String, double>{};
  for (final s in schemes) {
    categories[s.category] = (categories[s.category] ?? 0) + s.currentValue;
  }
  const labels = {'EQUITY': 'Equity', 'DEBT': 'Debt', 'HYBRID': 'Hybrid'};
  final allocation = <Map<String, Object>>[];
  var pctSoFar = 0.0;
  final entries = categories.entries.toList();
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    final pct = i == entries.length - 1
        ? r2(100 - pctSoFar)
        : r2(e.value / currentValue * 100);
    pctSoFar += pct;
    allocation.add({
      'category': e.key,
      'label': labels[e.key]!,
      'currentValue': r2(e.value),
      'percentage': pct,
    });
  }

  // Performance: invested grows with SIP contributions (₹10,000 a month);
  // current value follows the blended NAV curve and ends at today's value.
  final perfPoints = <Map<String, Object>>[];
  for (var i = 0; i < monthlyPoints.length; i++) {
    final isLast = i == monthlyPoints.length - 1;
    final inv = invested - (monthlyPoints.length - 1 - i) * 10000;
    final blended = schemes.fold<double>(0, (a, s) => a + s.navCurve[i] * s.currentValue) /
        currentValue;
    final ratio = currentValue / invested;
    final value = isLast ? currentValue : r2(inv * ratio * math.pow(blended, 0.85));
    perfPoints.add({
      'date': d(monthlyPoints[i]),
      'investedAmount': r2(inv),
      'currentValue': value,
    });
  }

  write('portfolio.json', {
    'investor': {'investorId': 'INV100245', 'name': 'Demo Investor'},
    'asOnDate': asOnDate,
    'summary': summary,
    'performance': {'period': '1Y', 'points': perfPoints},
    'assetAllocation': allocation,
    'holdings': [
      for (final s in schemes)
        {
          'schemeCode': s.code,
          'schemeName': s.name,
          'category': s.category,
          'subCategory': s.subCategory,
          'folioNumber': s.folio,
          'units': s.units,
          'currentNav': s.currentNav,
          'navDate': asOnDate,
          'investedAmount': s.invested,
          'currentValue': s.currentValue,
          'returns': s.returns,
          'absoluteReturnPercent': s.returnPct,
          'averageNav': s.averageNav,
          'hasActiveSip': sips.any((p) => p.schemeCode == s.code),
        },
    ],
  });

  // Schemes (fund master data, keyed by scheme code) ----------------------
  write('schemes.json', {
    for (final s in schemes)
      s.code: {
        'schemeCode': s.code,
        'schemeName': s.name,
        'category': s.category,
        'subCategory': s.subCategory,
        'plan': 'DIRECT',
        'option': 'GROWTH',
        'riskLevel': s.riskLevel,
        'fundInfo': {
          'benchmark': s.benchmark,
          'fundManager': s.fundManager,
          'expenseRatioPercent': s.expenseRatio,
          'exitLoad': s.exitLoad,
          'minSipAmount': s.minSip,
          'minLumpsumAmount': s.minLumpsum,
        },
        'navHistory': s.navHistory,
      },
  });

  // SIPs ------------------------------------------------------------------
  write('sips.json', {
    'summary': {
      'activeSipCount': sips.length,
      'totalMonthlyAmount': r2(sips.fold<double>(0, (a, s) => a + s.amount)),
    },
    'sips': [for (final s in sips) s.toJson()],
  });

  // Transactions (full detail records, newest first) ----------------------
  final specs = buildSpecs();
  final perDay = <String, int>{};
  final txns = <Map<String, Object?>>[];
  for (final spec in specs) {
    final key = d(spec.date).replaceAll('-', '').substring(2);
    final seq = (perDay[key] ?? 0) + 1;
    perDay[key] = seq;
    // Keep the transaction ID used in the brief's reference response.
    final id = spec.sipId == 'SIP000781' && d(spec.date) == '2026-11-16'
        ? 'TXN26111604'
        : 'TXN$key${seq.toString().padLeft(2, '0')}';
    txns.add(buildTxn(spec, id));
  }
  write('transactions.json', txns);

  print('\nSummary: ${jsonEncode(summary)}');
  print('Transactions: ${txns.length} '
      '(${txns.where((t) => t['status'] == 'PENDING').length} pending, '
      '${txns.where((t) => t['status'] == 'FAILED').length} failed)');
}
