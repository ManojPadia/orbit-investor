import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/format/formatters.dart';
import 'package:orbit_investor/features/calculator/application/calculator_controller.dart';
import 'package:orbit_investor/features/calculator/application/calculator_mode_controller.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_inputs.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';

void main() {
  late ProviderContainer c;
  CalculatorController controller() =>
      c.read(calculatorControllerProvider.notifier);
  CalculatorEvaluation evaluation() => c.read(calculatorEvaluationProvider);
  void selectMode(CalculatorMode mode) =>
      c.read(calculatorModeProvider.notifier).select(mode);

  setUp(() {
    c = ProviderContainer();
    // Keep the derived provider alive between reads, as the screen would.
    c.listen(calculatorEvaluationProvider, (_, _) {});
  });
  tearDown(() => c.dispose());

  test('starts with the brief defaults for each mode (CAL-02)', () {
    final state = c.read(calculatorControllerProvider);
    expect(
      state.sip,
      const CalculatorInputs(amount: '10000', annualReturn: '12', years: '10'),
    );
    expect(
      state.lumpsum,
      const CalculatorInputs(amount: '100000', annualReturn: '12', years: '10'),
    );
  });

  test('defaults produce the reference results for both modes', () {
    expect(Fmt.rupees(evaluation().result!.maturity), '₹23,23,391');
    selectMode(CalculatorMode.lumpsum);
    expect(Fmt.rupees(evaluation().result!.maturity), '₹3,10,585');
  });

  test('CAL-01: each mode keeps its own inputs', () {
    controller().setAmount('5000');
    controller().setYears('15');
    selectMode(CalculatorMode.lumpsum);
    controller().setAmount('250000');

    final state = c.read(calculatorControllerProvider);
    expect(state.sip.amount, '5000');
    expect(state.sip.years, '15');
    expect(state.lumpsum.amount, '250000');
    expect(state.lumpsum.years, '10');

    selectMode(CalculatorMode.sip);
    expect(evaluation().inputs.amount, '5000');
  });

  test('results update live as inputs change (CAL-04)', () {
    controller()
      ..setAmount('5000')
      ..setAnnualReturn('10')
      ..setYears('15');
    final r = evaluation().result!;
    expect(Fmt.rupees(r.invested), '₹9,00,000');
    expect(Fmt.rupees(r.estimatedReturns), '₹11,89,621');
    expect(Fmt.rupees(r.maturity), '₹20,89,621');
  });

  test('CAL-03: any invalid input hides the result and sets its message', () {
    controller().setAmount('499');
    expect(evaluation().result, isNull);
    expect(
      evaluation().amountError,
      AppStrings.amountOutOfRange('₹500', '₹1,00,000'),
    );
    expect(evaluation().annualReturnError, isNull);

    controller()
      ..setAmount('10000')
      ..setAnnualReturn('');
    expect(evaluation().result, isNull);
    expect(evaluation().annualReturnError, AppStrings.annualReturnRequired);

    controller()
      ..setAnnualReturn('12')
      ..setYears('41');
    expect(evaluation().result, isNull);
    expect(evaluation().yearsError, AppStrings.yearsOutOfRange);

    controller().setYears('10');
    expect(evaluation().result, isNotNull);
  });

  test('validates in the controller: trims and caps raw input', () {
    controller().setAmount('  12345678901234  ');
    expect(evaluation().inputs.amount, '123456789');
    expect(evaluation().result, isNull);

    controller().setYears(' 7 ');
    expect(evaluation().inputs.years, '7');

    controller().setAnnualReturn('12.34567');
    expect(evaluation().inputs.annualReturn, '12.345');
    expect(evaluation().annualReturnError, AppStrings.annualReturnTooPrecise);
  });

  test('sliders write snapped text (CAL-08)', () {
    controller()
      ..slideAmount(12345)
      ..slideAnnualReturn(12.3)
      ..slideYears(7.6);
    expect(
      evaluation().inputs,
      const CalculatorInputs(amount: '12500', annualReturn: '12.5', years: '8'),
    );

    controller().slideAnnualReturn(14.9);
    expect(evaluation().inputs.annualReturn, '15');

    selectMode(CalculatorMode.lumpsum);
    controller().slideAmount(123456);
    expect(evaluation().inputs.amount, '123000');
  });

  test('slider positions clamp the typed value and fall back to defaults', () {
    controller().setAmount('200');
    expect(evaluation().amountSliderValue, 500);
    controller().setAmount('');
    expect(evaluation().amountSliderValue, 10000);
    controller().setAnnualReturn('NaN');
    expect(evaluation().annualReturnSliderValue, 12);
    controller().setYears('99');
    expect(evaluation().yearsSliderValue, 40);
  });

  test('inputs are kept while nothing watches the calculator (tab switch)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(calculatorEvaluationProvider, (_, _) {});
    container.read(calculatorControllerProvider.notifier).setAmount('7000');
    sub.close();

    expect(container.read(calculatorControllerProvider).sip.amount, '7000');
  });
}
