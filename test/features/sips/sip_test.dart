import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/enums/api_enums.dart';
import 'package:orbit_investor/features/sips/domain/sip.dart';

import '../../helpers/home_fakes.dart';

void main() {
  group('ActiveSips.fromJson', () {
    test('keeps API order and the API summary totals', () {
      final sips = ActiveSips.fromJson({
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
      });
      expect(sips.sips.map((s) => s.sipId), ['B', 'A']);
      expect(sips.activeCount, 2);
      expect(sips.totalMonthlyAmount, 5000.0);
      expect(sips.sips[0].endDate, isNull);
      expect(sips.sips[1].frequency, SipFrequency.unknown);
    });

    test('an empty list is empty', () {
      expect(ActiveSips.fromJson({'sips': <Object>[]}).isEmpty, isTrue);
    });
  });

  group('isDueSoon (HOM-11)', () {
    final today = DateTime(2026, 12, 2, 18, 30);
    Sip dueOn(DateTime d) => sampleSip(next: d);

    test('today and up to 7 days ahead are due soon', () {
      expect(dueOn(DateTime(2026, 12, 2)).isDueSoon(today), isTrue);
      expect(dueOn(DateTime(2026, 12, 5)).isDueSoon(today), isTrue);
      expect(dueOn(DateTime(2026, 12, 9)).isDueSoon(today), isTrue);
    });

    test('8 days ahead and past dates are not', () {
      expect(dueOn(DateTime(2026, 12, 10)).isDueSoon(today), isFalse);
      expect(dueOn(DateTime(2026, 12, 1)).isDueSoon(today), isFalse);
    });
  });
}
