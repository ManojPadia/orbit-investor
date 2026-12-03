import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/sips/domain/entities/sip.dart';

import '../../../helpers/home_fakes.dart';

void main() {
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
