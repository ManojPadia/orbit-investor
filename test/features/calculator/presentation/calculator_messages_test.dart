import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_validators.dart';
import 'package:orbit_investor/features/calculator/presentation/calculator_messages.dart';

// The rules worded for the form. Messages are literals on purpose: a copy change that breaks the brief's
// wording (CAL-03) must fail here.
void main() {
  group('amount (CAL-02 / CAL-03)', () {
    const sip = CalculatorMode.sip;
    const lumpsum = CalculatorMode.lumpsum;

    test('empty', () {
      expect(CalculatorValidators.amount('', sip)?.message(sip), 'Enter an amount');
      expect(CalculatorValidators.amount('   ', lumpsum)?.message(lumpsum), 'Enter an amount');
    });

    test('non-numeric or not whole rupees', () {
      for (final raw in ['abc', '10,000', '500.50', '-500', '1e5']) {
        expect(
          CalculatorValidators.amount(raw, sip)?.message(sip),
          'Enter the amount in whole rupees',
          reason: raw,
        );
      }
    });

    test('SIP range is ₹500 to ₹1,00,000 (brief wording)', () {
      const message = 'Enter an amount between ₹500 and ₹1,00,000';
      expect(CalculatorValidators.amount('499', sip)?.message(sip), message);
      expect(CalculatorValidators.amount('100001', sip)?.message(sip), message);
      expect(CalculatorValidators.amount('500', sip)?.message(sip), isNull);
      expect(CalculatorValidators.amount('100000', sip)?.message(sip), isNull);
      expect(CalculatorValidators.amount(' 10000 ', sip)?.message(sip), isNull);
    });

    test('lumpsum range is ₹1,000 to ₹1,00,00,000', () {
      const message = 'Enter an amount between ₹1,000 and ₹1,00,00,000';
      expect(CalculatorValidators.amount('999', lumpsum)?.message(lumpsum), message);
      expect(CalculatorValidators.amount('10000001', lumpsum)?.message(lumpsum), message);
      expect(CalculatorValidators.amount('1000', lumpsum)?.message(lumpsum), isNull);
      expect(CalculatorValidators.amount('10000000', lumpsum)?.message(lumpsum), isNull);
    });

    test('parseAmount returns the value only when valid', () {
      expect(CalculatorValidators.parseAmount('0500', sip), 500);
      expect(CalculatorValidators.parseAmount('499', sip), isNull);
    });
  });

  group('expected return', () {
    test('empty', () {
      expect(
        CalculatorValidators.annualReturn('')?.message,
        'Enter the expected return',
      );
    });

    test('non-numeric', () {
      for (final raw in ['abc', '1.2.3', '.', '12%', '-5']) {
        expect(
          CalculatorValidators.annualReturn(raw)?.message,
          'Enter the return as a number, e.g. 12.5',
          reason: raw,
        );
      }
    });

    test('more than two decimal places', () {
      expect(
        CalculatorValidators.annualReturn('12.345')?.message,
        'Use up to 2 decimal places',
      );
    });

    test('range is 1% to 30%', () {
      const message = 'Enter a return between 1% and 30%';
      expect(CalculatorValidators.annualReturn('0.99')?.message, message);
      expect(CalculatorValidators.annualReturn('30.01')?.message, message);
      for (final ok in ['1', '30', '12.5', '12.25', '12.', '7.5']) {
        expect(CalculatorValidators.annualReturn(ok)?.message, isNull, reason: ok);
      }
      expect(CalculatorValidators.parseAnnualReturn('12.25'), 12.25);
    });
  });

  group('years', () {
    test('empty', () {
      expect(CalculatorValidators.years('')?.message, 'Enter the number of years');
    });

    test('non-numeric or not whole', () {
      for (final raw in ['ten', '2.5', '-1']) {
        expect(
          CalculatorValidators.years(raw)?.message,
          'Enter the duration in whole years',
          reason: raw,
        );
      }
    });

    test('range is 1 to 40 years', () {
      const message = 'Enter a duration between 1 and 40 years';
      expect(CalculatorValidators.years('0')?.message, message);
      expect(CalculatorValidators.years('41')?.message, message);
      expect(CalculatorValidators.years('1')?.message, isNull);
      expect(CalculatorValidators.years('40')?.message, isNull);
      expect(CalculatorValidators.parseYears('40'), 40);
    });
  });
}
