import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/presentation/format/formatters.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/calculator/domain/returns_calculator.dart';

/// CAL-06: the brief's reference cases, rounded to the nearest rupee.
const _cases = [
  (
    CalculatorMode.sip,
    10000,
    12.0,
    10,
    '₹12,00,000',
    '₹11,23,391',
    '₹23,23,391',
  ),
  (CalculatorMode.sip, 5000, 10.0, 15, '₹9,00,000', '₹11,89,621', '₹20,89,621'),
  (CalculatorMode.sip, 2500, 8.0, 5, '₹1,50,000', '₹34,917', '₹1,84,917'),
  (
    CalculatorMode.lumpsum,
    100000,
    12.0,
    10,
    '₹1,00,000',
    '₹2,10,585',
    '₹3,10,585',
  ),
  (CalculatorMode.lumpsum, 50000, 8.0, 5, '₹50,000', '₹23,466', '₹73,466'),
  (
    CalculatorMode.lumpsum,
    250000,
    10.0,
    20,
    '₹2,50,000',
    '₹14,31,875',
    '₹16,81,875',
  ),
];

void main() {
  group('CAL-06 reference cases', () {
    for (final (mode, amount, rate, years, invested, returns, maturity)
        in _cases) {
      test('${mode.name} ₹$amount at $rate% for $years years', () {
        final r = ReturnsCalculator.calculate(
          mode,
          amount: amount.toDouble(),
          annualReturnPercent: rate,
          years: years,
        );
        expect(Fmt.rupees(r.invested), invested);
        expect(Fmt.rupees(r.estimatedReturns), returns);
        expect(Fmt.rupees(r.maturity), maturity);
      });
    }
  });

  test('SIP is an annuity due: one month at 12% grows by exactly 1%', () {
    final r = ReturnsCalculator.sip(
      monthlyAmount: 1000,
      annualReturnPercent: 12,
      years: 1,
    );
    expect(r.invested, 12000);
    // First instalment compounds 12 months, last one 1 month.
    var expected = 0.0;
    for (var month = 1; month <= 12; month++) {
      expected += 1000 * _pow(1.01, month);
    }
    expect(r.maturity, closeTo(expected, 1e-6));
  });

  test('keeps full precision: nothing is rounded before display', () {
    final r = ReturnsCalculator.sip(
      monthlyAmount: 10000,
      annualReturnPercent: 12,
      years: 10,
    );
    expect(r.maturity, isNot(r.maturity.roundToDouble()));
    expect(r.maturity, closeTo(2323390.76, 0.01));
    expect(r.estimatedReturns, r.maturity - r.invested);
  });

  test('lumpsum compounds annually', () {
    final r = ReturnsCalculator.lumpsum(
      amount: 1000,
      annualReturnPercent: 10,
      years: 2,
    );
    expect(r.invested, 1000);
    expect(r.maturity, closeTo(1210, 1e-9));
  });

  test('handles the largest inputs without overflow', () {
    final r = ReturnsCalculator.lumpsum(
      amount: 10000000,
      annualReturnPercent: 30,
      years: 40,
    );
    expect(r.maturity.isFinite, isTrue);
    expect(r.estimatedReturns, greaterThan(0));
  });
}

double _pow(double base, int exp) {
  var result = 1.0;
  for (var i = 0; i < exp; i++) {
    result *= base;
  }
  return result;
}
