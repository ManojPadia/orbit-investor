import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/presentation/format/formatters.dart';

void main() {
  group('Fmt', () {
    test('money uses Indian grouping and 2 decimals', () {
      expect(Fmt.money(510273.22), '₹5,10,273.22');
      expect(Fmt.money(445000), '₹4,45,000.00');
      expect(Fmt.money(0.25), '₹0.25');
      expect(Fmt.money(12345678.9), '₹1,23,45,678.90');
    });

    test('signedMoney adds + or − sign', () {
      expect(Fmt.signedMoney(65273.22), '+₹65,273.22');
      expect(Fmt.signedMoney(-1200), '−₹1,200.00');
      expect(Fmt.signedMoney(0), '+₹0.00');
      expect(Fmt.signedMoney(-0.001), '+₹0.00');
    });

    test('rupees shows whole rupees', () {
      expect(Fmt.rupees(2323391.4), '₹23,23,391');
      expect(Fmt.rupees(310584.82), '₹3,10,585');
    });

    test('signedPercent has 2 decimals and a sign', () {
      expect(Fmt.signedPercent(14.67), '+14.67%');
      expect(Fmt.signedPercent(-3.1), '−3.10%');
      expect(Fmt.signedPercent(0), '+0.00%');
    });

    test('NAV has 4 decimals and units 3 decimals', () {
      expect(Fmt.nav(102.4567), '102.4567');
      expect(Fmt.nav(101.88), '101.8800');
      expect(Fmt.units(1785.432), '1,785.432');
      expect(Fmt.units(49.075), '49.075');
    });

    test('dates use dd MMM yyyy', () {
      expect(Fmt.date(DateTime(2026, 11, 16)), '16 Nov 2026');
      expect(Fmt.date(DateTime(2026, 12, 5)), '05 Dec 2026');
    });

    test('compactRupees for chart axes', () {
      expect(Fmt.compactRupees(510273), '₹5.1L');
      expect(Fmt.compactRupees(12000000), '₹1.2Cr');
      expect(Fmt.compactRupees(45000), '₹45K');
    });
  });
}
