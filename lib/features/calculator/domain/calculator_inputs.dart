import '../../../core/constants/app_constants.dart';
import 'calculator_mode.dart';
import 'calculator_validators.dart';
import 'returns_calculator.dart';

/// What the user typed for one mode, exactly as text, so a half-typed or
/// invalid value survives a mode or tab switch (CAL-01).
class CalculatorInputs {
  const CalculatorInputs({
    required this.amount,
    required this.annualReturn,
    required this.years,
  });

  /// The brief's defaults for [mode] (CAL-02).
  factory CalculatorInputs.defaults(CalculatorMode mode) => CalculatorInputs(
    amount: '${mode.amountDefault}',
    annualReturn: '${AppConstants.annualReturnDefault}',
    years: '${AppConstants.yearsDefault}',
  );

  final String amount;
  final String annualReturn;
  final String years;

  CalculatorInputs copyWith({
    String? amount,
    String? annualReturn,
    String? years,
  }) => CalculatorInputs(
    amount: amount ?? this.amount,
    annualReturn: annualReturn ?? this.annualReturn,
    years: years ?? this.years,
  );

  @override
  bool operator ==(Object other) =>
      other is CalculatorInputs &&
      other.amount == amount &&
      other.annualReturn == annualReturn &&
      other.years == years;

  @override
  int get hashCode => Object.hash(amount, annualReturn, years);
}

/// One mode's inputs checked and, when all are valid, calculated. This is
/// everything the screen renders.
class CalculatorEvaluation {
  const CalculatorEvaluation._({
    required this.mode,
    required this.inputs,
    required this.amountError,
    required this.annualReturnError,
    required this.yearsError,
    required this.result,
  });

  factory CalculatorEvaluation.of(
    CalculatorMode mode,
    CalculatorInputs inputs,
  ) {
    final amount = CalculatorValidators.parseAmount(inputs.amount, mode);
    final rate = CalculatorValidators.parseAnnualReturn(inputs.annualReturn);
    final years = CalculatorValidators.parseYears(inputs.years);
    return CalculatorEvaluation._(
      mode: mode,
      inputs: inputs,
      amountError: CalculatorValidators.amount(inputs.amount, mode),
      annualReturnError: CalculatorValidators.annualReturn(inputs.annualReturn),
      yearsError: CalculatorValidators.years(inputs.years),
      // CAL-03: no result while any input is invalid.
      result: amount == null || rate == null || years == null
          ? null
          : ReturnsCalculator.calculate(
              mode,
              amount: amount.toDouble(),
              annualReturnPercent: rate,
              years: years,
            ),
    );
  }

  final CalculatorMode mode;
  final CalculatorInputs inputs;
  final AmountError? amountError;
  final AnnualReturnError? annualReturnError;
  final YearsError? yearsError;
  final CalculationResult? result;

  // Slider positions (CAL-08): the typed value, clamped into range; the
  // default while the field cannot be read as a number.
  double get amountSliderValue => _clamp(
    double.tryParse(inputs.amount.trim()),
    mode.amountDefault,
    mode.amountMin,
    mode.amountMax,
  );

  double get annualReturnSliderValue => _clamp(
    double.tryParse(inputs.annualReturn.trim()),
    AppConstants.annualReturnDefault,
    AppConstants.annualReturnMin,
    AppConstants.annualReturnMax,
  );

  double get yearsSliderValue => _clamp(
    double.tryParse(inputs.years.trim()),
    AppConstants.yearsDefault,
    AppConstants.yearsMin,
    AppConstants.yearsMax,
  );

  static double _clamp(double? value, num fallback, num min, num max) =>
      // tryParse accepts "NaN", which a Slider would assert on.
      (value == null || value.isNaN ? fallback : value)
          .clamp(min, max)
          .toDouble();
}

/// Turns a slider position into field text, snapped to the slider's step.
abstract final class SliderText {
  static String amount(double value, CalculatorMode mode) {
    final step = mode.amountSliderStep;
    return '${(value / step).round() * step}';
  }

  /// `12`, `12.5`: no trailing `.0` for whole percentages.
  static String annualReturn(double value) {
    const step = AppConstants.annualReturnSliderStep;
    final snapped = (value / step).round() * step;
    return snapped == snapped.roundToDouble()
        ? '${snapped.round()}'
        : '$snapped';
  }

  static String years(double value) => '${value.round()}';
}
