import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_validators.dart';

/// The rules themselves (CAL-02 / CAL-03); their wording is tested in
/// presentation.
void main() {
  test('amount', () {
    const sip = CalculatorMode.sip;
    expect(CalculatorValidators.amount(' ', sip), AmountError.required);
    expect(CalculatorValidators.amount('500.5', sip), AmountError.notWhole);
    expect(CalculatorValidators.amount('499', sip), AmountError.outOfRange);
    expect(
      CalculatorValidators.amount('999', CalculatorMode.lumpsum),
      AmountError.outOfRange,
    );
    expect(CalculatorValidators.amount('500', sip), isNull);
  });

  test('annual return', () {
    expect(CalculatorValidators.annualReturn(''), AnnualReturnError.required);
    expect(
      CalculatorValidators.annualReturn('1.2.3'),
      AnnualReturnError.notNumber,
    );
    expect(
      CalculatorValidators.annualReturn('12.345'),
      AnnualReturnError.tooPrecise,
    );
    expect(
      CalculatorValidators.annualReturn('30.01'),
      AnnualReturnError.outOfRange,
    );
    expect(CalculatorValidators.annualReturn('12.5'), isNull);
  });

  test('years', () {
    expect(CalculatorValidators.years(''), YearsError.required);
    expect(CalculatorValidators.years('2.5'), YearsError.notWhole);
    expect(CalculatorValidators.years('41'), YearsError.outOfRange);
    expect(CalculatorValidators.years('40'), isNull);
  });
}
