import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/json_reader.dart';
import 'package:orbit_investor/core/data/network/mock/mock_backend.dart';

void main() {
  final now = DateTime.utc(2026, 11, 20, 10);
  late MockBackend backend;
  late Map<String, dynamic> auth;

  setUp(() {
    backend = MockBackend(
      loadAsset: (file) => File('assets/mock/$file').readAsString(),
      clock: () => now,
    );
    auth = {
      'Authorization':
          'Bearer ${MockBackend.issueToken('INV100245', now.add(const Duration(minutes: 5)))}',
    };
  });

  group('login', () {
    test('accepts only the demo credentials', () async {
      final ok = await backend.handle(
        method: 'POST',
        path: '/auth/login',
        body: {'username': 'demo.investor', 'password': 'Demo@1234'},
      );
      expect(ok.statusCode, 200);
      expect(asJsonObject(ok.body).str('token'), startsWith('mock.'));

      final bad = await backend.handle(
        method: 'POST',
        path: '/auth/login',
        body: {'username': 'demo.investor', 'password': 'wrong-pass'},
      );
      expect(bad.statusCode, 401);
      expect(bad.body.toString(), contains('INVALID_CREDENTIALS'));
    });

    test('rejects requests without a valid, unexpired token', () async {
      final noToken = await backend.handle(method: 'GET', path: '/sips/active');
      expect(noToken.statusCode, 401);

      final expired = await backend.handle(
        method: 'GET',
        path: '/sips/active',
        headers: {
          'Authorization':
              'Bearer ${MockBackend.issueToken('INV100245', now.subtract(const Duration(seconds: 1)))}',
        },
      );
      expect(expired.statusCode, 401);
    });
  });

  group('transactions', () {
    Future<Map<String, dynamic>> page(int n, {String? status}) async {
      final r = await backend.handle(
        method: 'GET',
        path: '/transactions',
        query: {'page': n, 'pageSize': 10, 'status': ?status},
        headers: auth,
      );
      expect(r.statusCode, 200);
      return asJsonObject(r.body);
    }

    test('paginates newest first and reports the last page', () async {
      final p1 = await page(1);
      final p3 = await page(3);
      expect(p1.list('items', (i) => i), hasLength(10));
      expect(p1.boolean('hasMore'), isTrue);
      expect(p1.integer('totalItems'), greaterThanOrEqualTo(18));
      expect(p3.boolean('hasMore'), isFalse);

      final dates = p1.list('items', (i) => i.date('transactionDate'));
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].isAfter(dates[i - 1]), isFalse);
      }
    });

    test('contains at least one PENDING and one FAILED transaction', () async {
      expect((await page(1, status: 'PENDING')).integer('totalItems'), greaterThan(0));
      expect((await page(1, status: 'FAILED')).integer('totalItems'), greaterThan(0));
    });

    test('details follow the null rules of the brief', () async {
      final all = [
        for (var p = 1; p <= 3; p++) ...(await page(p)).list('items', (i) => i),
      ];
      for (final row in all) {
        final r = await backend.handle(
          method: 'GET',
          path: '/transactions/${row['transactionId']}',
          headers: auth,
        );
        final d = asJsonObject(r.body);
        final status = d.str('status');
        if (status != 'SUCCESS') {
          expect(d['nav'], isNull);
          expect(d['units'], isNull);
        }
        if (status == 'FAILED') {
          expect(d.str('failureReason'), isNotEmpty);
          expect(d.dbl('netAmount'), 0);
        }
        if (d.str('transactionType') != 'SIP') expect(d['sipId'], isNull);
      }
    });

    test('unknown transaction returns 404', () async {
      final r = await backend.handle(
        method: 'GET',
        path: '/transactions/TXN00000000',
        headers: auth,
      );
      expect(r.statusCode, 404);
    });
  });

  group('portfolio data is consistent', () {
    test('summary equals the sum of holdings', () async {
      final r = await backend.handle(
        method: 'GET',
        path: '/portfolio/holdings',
        headers: auth,
      );
      final body = asJsonObject(r.body);
      final holdings = body.list('holdings', (h) => h);
      final total = holdings.fold<double>(0, (a, h) => a + h.dbl('currentValue'));
      expect(body.obj('summary').dbl('currentValue'), closeTo(total, 0.011));
      expect(body.obj('summary').integer('schemeCount'), holdings.length);
    });

    test('allocation percentages add up to 100', () async {
      final r = await backend.handle(
        method: 'GET',
        path: '/portfolio/summary',
        headers: auth,
      );
      final allocation =
          asJsonObject(r.body).list('assetAllocation', (a) => a.dbl('percentage'));
      expect(allocation.fold<double>(0, (a, b) => a + b), closeTo(100, 0.001));
    });

    test('scheme details need a matching folio', () async {
      final ok = await backend.handle(
        method: 'GET',
        path: '/schemes/S101',
        query: {'folio': '1023456789'},
        headers: auth,
      );
      expect(ok.statusCode, 200);
      expect(asJsonObject(ok.body).obj('activeSip').str('sipId'), 'SIP000781');

      final wrongFolio = await backend.handle(
        method: 'GET',
        path: '/schemes/S101',
        query: {'folio': '999'},
        headers: auth,
      );
      expect(wrongFolio.statusCode, 404);
    });
  });
}
