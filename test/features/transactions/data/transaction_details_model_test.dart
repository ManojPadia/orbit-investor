import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/presentation/enum_labels.dart';
import 'package:orbit_investor/features/transactions/data/models/transaction_details_model.dart';
import 'package:orbit_investor/features/transactions/presentation/transaction_labels.dart';

Map<String, dynamic> _json({
  String status = 'SUCCESS',
  String type = 'SIP',
  Object? overrides,
}) => {
  'transactionId': 'TXN26111604',
  'schemeCode': 'S101',
  'schemeName': 'Orbit Large Cap Fund - Direct Plan - Growth',
  'category': 'EQUITY',
  'folioNumber': '1023456789',
  'transactionType': type,
  'sipId': 'SIP000781',
  'instalmentNumber': 35,
  'transactionDate': '2026-11-16',
  'status': status,
  'statusMessage': 'Units allotted successfully.',
  'amount': 5000.00,
  'nav': 101.8800,
  'navDate': '2026-11-16',
  'units': 49.075,
  'charges': {
    'stampDuty': 0.25,
    'stt': 0.00,
    'exitLoad': 0.00,
    'totalCharges': 0.25,
  },
  'netAmount': 4999.75,
  'paymentMode': 'MANDATE',
  'bankName': 'HDFC Bank',
  'maskedAccountNumber': 'XXXXXX4521',
  'failureReason': null,
  'statusHistory': [
    {'label': 'Units allotted', 'timestamp': '2026-11-17T18:20:05+05:30'},
  ],
  ...?overrides as Map<String, dynamic>?,
};

void main() {
  test('parses the brief 5.6 response exactly as sent', () {
    final d = TransactionDetailsModel.fromJson(_json()).toEntity();
    expect(d.transactionId, 'TXN26111604');
    expect(d.category, AssetCategory.equity);
    expect(d.type, TransactionType.sip);
    expect(d.sipId, 'SIP000781');
    expect(d.instalmentNumber, 35);
    expect(d.nav, 101.88);
    expect(d.units, 49.075);
    expect(d.charges!.stampDuty, 0.25);
    expect(d.charges!.totalCharges, 0.25);
    expect(d.netAmount, 4999.75);
    expect(d.paymentMode, PaymentMode.mandate);
    expect(d.maskedAccountNumber, 'XXXXXX4521');
    expect(d.statusHistory.single.label, 'Units allotted');
    expect(d.isAwaitingAllotment, isFalse);
    expect(d.hasAllotment, isTrue);
    expect(d.showsFailure, isFalse);
    expect(d.hasSipInfo, isTrue);
  });

  test(
    'TXD-03: PENDING with null NAV, NAV date and units awaits allotment',
    () {
      final d = TransactionDetailsModel.fromJson(
        _json(
          status: 'PENDING',
          overrides: {'nav': null, 'navDate': null, 'units': null},
        ),
      ).toEntity();
      expect(d.nav, isNull);
      expect(d.navDate, isNull);
      expect(d.units, isNull);
      expect(d.isAwaitingAllotment, isTrue);
      expect(d.hasAllotment, isFalse);
    },
  );

  test('TXD-03: FAILED shows its reason; non-SIP has no SIP fields', () {
    final d = TransactionDetailsModel.fromJson(
      _json(
        status: 'FAILED',
        type: 'PURCHASE',
        overrides: {
          'sipId': null,
          'instalmentNumber': null,
          'nav': null,
          'navDate': null,
          'units': null,
          'netAmount': 0,
          'failureReason': 'Payment declined by the bank.',
        },
      ),
    ).toEntity();
    expect(d.showsFailure, isTrue);
    expect(d.failureReason, 'Payment declined by the bank.');
    expect(d.netAmount, 0);
    expect(d.hasSipInfo, isFalse);
    // A FAILED transaction is not "awaiting": there is no fallback, so the
    // allotment rows are simply hidden.
    expect(d.isAwaitingAllotment, isFalse);
    expect(d.hasAllotment, isFalse);
  });

  test('COM-04: unknown enum values never throw', () {
    final d = TransactionDetailsModel.fromJson(
      _json(
        type: 'STP',
        status: 'REVERSED',
        overrides: {'category': 'GOLD', 'paymentMode': 'CHEQUE'},
      ),
    ).toEntity();
    expect(d.type, TransactionType.unknown);
    expect(d.status, TransactionStatus.unknown);
    expect(d.category, AssetCategory.unknown);
    expect(d.categoryLabel, 'GOLD');
    expect(d.paymentMode, PaymentMode.unknown);
    expect(d.paymentMode!.label, 'Other');
  });

  test('missing optional blocks are null, not zero', () {
    final json = _json()
      ..remove('charges')
      ..remove('paymentMode')
      ..remove('statusHistory');
    final d = TransactionDetailsModel.fromJson(json).toEntity();
    expect(d.charges, isNull);
    expect(d.paymentMode, isNull);
    expect(d.statusHistory, isEmpty);
  });

  test('a wrongly typed required field throws FormatException', () {
    expect(
      () => TransactionDetailsModel.fromJson(_json(overrides: {'amount': 'lots'})).toEntity(),
      throwsA(isA<CheckedFromJsonException>()),
    );
  });

  test('every transaction in the mock dataset parses', () {
    final raw = jsonDecode(
      File('assets/mock/transactions.json').readAsStringSync(),
    ) as List<Object?>;
    final all = [
      for (final t in raw)
        TransactionDetailsModel.fromJson((t! as Map).cast<String, dynamic>()).toEntity(),
    ];
    expect(all.length, greaterThanOrEqualTo(18));
    expect(all.any((t) => t.isAwaitingAllotment), isTrue);
    expect(all.any((t) => t.showsFailure), isTrue);
    for (final t in all.where((t) => t.status == TransactionStatus.failed)) {
      expect(t.netAmount, 0);
    }
  });
}
