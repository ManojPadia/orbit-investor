import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:orbit_investor/core/data/network/api_endpoints.dart';
import 'package:orbit_investor/core/data/network/mock/mock_backend.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/portfolio/data/models/holding_model.dart';
import 'package:orbit_investor/features/portfolio/data/models/scheme_details_model.dart';

/// Parses the real mock-server responses, so the models track the dataset.
void main() {
  late MockBackend backend;
  late String token;

  setUpAll(() {
    backend = MockBackend(
      loadAsset: (f) async => File('assets/mock/$f').readAsStringSync(),
    );
    token = MockBackend.issueToken(
      'INV',
      DateTime.now().add(const Duration(hours: 1)),
    );
  });

  Future<Map<String, dynamic>> get(
    String path, [
    Map<String, dynamic> query = const {},
  ]) async {
    final r = await backend.handle(
      method: 'GET',
      path: path,
      query: query,
      headers: {'Authorization': 'Bearer $token'},
    );
    return jsonDecode(jsonEncode(r.body)) as Map<String, dynamic>;
  }

  group('Holdings.fromJson (brief 5.3)', () {
    test('parses totals and every holding as sent', () async {
      final h = HoldingsModel.fromJson(await get(ApiEndpoints.holdings)).toEntity();
      expect(h.totals.currentValue, 510279.27);
      expect(h.totals.schemeCount, 4);
      expect(h.totals.folioCount, 2);
      expect(h.holdings.map((x) => x.schemeCode), [
        'S101',
        'S102',
        'S103',
        'S104',
      ]);
      final first = h.holdings.first;
      expect(first.category, AssetCategory.equity);
      expect(first.subCategory, 'Large Cap');
      expect(first.folioNumber, '1023456789');
      expect(first.returns, 32929.47);
      expect(first.absoluteReturnPercent, 21.95);
      expect(first.hasActiveSip, isTrue);
      expect(h.holdings[2].hasActiveSip, isFalse);
    });

    test('COM-04: an unknown category is "Other", never an error', () {
      final h = HoldingModel.fromJson({
        'schemeCode': 'X',
        'schemeName': 'Gold ETF FoF',
        'category': 'GOLD',
        'folioNumber': '1',
        'investedAmount': 1,
        'currentValue': 1,
        'returns': 0,
        'absoluteReturnPercent': 0,
      }).toEntity();
      expect(h.category, AssetCategory.unknown);
      expect(h.subCategory, '');
      expect(h.hasActiveSip, isFalse);
    });

    test('a missing holdings list is empty', () {
      final h = HoldingsModel.fromJson({
        'asOnDate': '2026-11-20',
        'summary': {
          'currentValue': 0,
          'investedAmount': 0,
          'returns': 0,
          'absoluteReturnPercent': 0,
        },
      }).toEntity();
      expect(h.isEmpty, isTrue);
    });

    test('a wrongly typed required field is rejected', () {
      expect(
        () => HoldingModel.fromJson({'schemeCode': 'X', 'currentValue': 'lots'}).toEntity(),
        throwsA(isA<CheckedFromJsonException>()),
      );
    });
  });

  group('SchemeDetails.fromJson (brief 5.4)', () {
    test('parses header, holding, fund info, SIP and NAV history', () async {
      final s = SchemeDetailsModel.fromJson(
        await get(ApiEndpoints.scheme('S101'), {'folio': '1023456789'}),
      ).toEntity();
      expect(s.schemeName, startsWith('Orbit Large Cap Fund'));
      expect(s.plan, SchemePlan.direct);
      expect(s.option, SchemeOption.growth);
      expect(s.riskLevel, RiskLevel.veryHigh);
      expect(s.holding.units, 1785.432);
      expect(s.holding.averageNav, 84.0133);
      expect(s.holding.currentNav, 102.4567);
      expect(s.fundInfo.benchmark, 'NIFTY 100 TRI');
      expect(s.fundInfo.expenseRatioPercent, 0.68);
      expect(s.activeSip!.sipId, 'SIP000781');
      expect(s.activeSip!.frequency, SipFrequency.monthly);
      expect(s.navHistory, hasLength(13));
      expect(s.canChartNav, isTrue);
    });

    test('SCH-03: a folio without a SIP has a null activeSip', () async {
      final s = SchemeDetailsModel.fromJson(
        await get(ApiEndpoints.scheme('S103'), {'folio': '2034567891'}),
      ).toEntity();
      expect(s.activeSip, isNull);
      expect(s.riskLevel, RiskLevel.lowToModerate);
    });

    test('unknown enums are "Other"; missing NAV history hides the chart', () {
      final s = SchemeDetailsModel.fromJson({
        'schemeCode': 'X',
        'schemeName': 'X',
        'category': 'GOLD',
        'plan': 'INSTITUTIONAL',
        'option': 'BONUS',
        'riskLevel': 'EXTREME',
        'holding': {
          'folioNumber': '1',
          'units': 1,
          'currentNav': 1,
          'investedAmount': 1,
          'currentValue': 1,
          'returns': 0,
          'absoluteReturnPercent': 0,
        },
        'fundInfo': <String, dynamic>{},
      }).toEntity();
      expect(s.category, AssetCategory.unknown);
      expect(s.plan, SchemePlan.unknown);
      expect(s.option, SchemeOption.unknown);
      expect(s.riskLevel, RiskLevel.unknown);
      expect(s.holding.averageNav, isNull);
      expect(s.fundInfo.benchmark, isNull);
      expect(s.canChartNav, isFalse);
    });
  });
}
