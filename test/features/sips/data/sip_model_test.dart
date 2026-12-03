import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/features/sips/data/models/sip_model.dart';

void main() {
  group('ActiveSipsModel → ActiveSips', () {
    test('keeps API order and the API summary totals', () {
      final sips = ActiveSipsModel.fromJson({
        'summary': {'activeSipCount': 2, 'totalMonthlyAmount': 5000.0},
        'sips': [
          {
            'sipId': 'B',
            'schemeCode': 'S1',
            'schemeName': 'B fund',
            'amount': 2000,
            'frequency': 'MONTHLY',
            'nextInstalmentDate': '2026-11-25',
            'endDate': null,
          },
          {
            'sipId': 'A',
            'schemeCode': 'S2',
            'schemeName': 'A fund',
            'amount': 3000,
            'frequency': 'FORTNIGHTLY',
            'nextInstalmentDate': '2026-12-05',
          },
        ],
      }).toEntity();
      expect(sips.sips.map((s) => s.sipId), ['B', 'A']);
      expect(sips.activeCount, 2);
      expect(sips.totalMonthlyAmount, 5000.0);
      expect(sips.sips[0].endDate, isNull);
      expect(sips.sips[1].frequency, SipFrequency.unknown);
    });

    test('an empty list is empty', () {
      expect(ActiveSipsModel.fromJson({'sips': <Object>[]}).toEntity().isEmpty, isTrue);
    });
  });
}
