import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/calculator_inputs.dart';
import '../../domain/calculator_mode.dart';
import 'calculator_mode_controller.dart';

/// Each mode's inputs, kept separately (CAL-01).
class CalculatorFormState {
  const CalculatorFormState({required this.sip, required this.lumpsum});

  factory CalculatorFormState.defaults() => CalculatorFormState(
    sip: CalculatorInputs.defaults(CalculatorMode.sip),
    lumpsum: CalculatorInputs.defaults(CalculatorMode.lumpsum),
  );

  final CalculatorInputs sip;
  final CalculatorInputs lumpsum;

  CalculatorInputs inputsFor(CalculatorMode mode) => switch (mode) {
    CalculatorMode.sip => sip,
    CalculatorMode.lumpsum => lumpsum,
  };

  CalculatorFormState withInputs(
    CalculatorMode mode,
    CalculatorInputs inputs,
  ) => switch (mode) {
    CalculatorMode.sip => CalculatorFormState(sip: inputs, lumpsum: lumpsum),
    CalculatorMode.lumpsum => CalculatorFormState(sip: sip, lumpsum: inputs),
  };
}

/// Calculator input state. Edits apply to the selected mode only, so
/// switching modes keeps each one's values. Not auto-disposed: the inputs
/// survive tab switches (NAV-03).
///
/// Results are live (CAL-04, our choice over a Calculate button): the
/// [calculatorEvaluationProvider] recomputes on every edit, which is cheap
/// pure maths, so the user sees the effect of each change immediately.
class CalculatorController extends Notifier<CalculatorFormState> {
  @override
  CalculatorFormState build() => CalculatorFormState.defaults();

  CalculatorMode get _mode => ref.read(calculatorModeProvider);

  CalculatorInputs get _inputs => state.inputsFor(_mode);

  void _update(CalculatorInputs inputs) {
    if (inputs != _inputs) state = state.withInputs(_mode, inputs);
  }

  void setAmount(String raw) => _update(
    _inputs.copyWith(amount: _sanitize(raw, AppConstants.amountInputCap)),
  );

  void setAnnualReturn(String raw) => _update(
    _inputs.copyWith(
      annualReturn: _sanitize(raw, AppConstants.annualReturnInputCap),
    ),
  );

  void setYears(String raw) => _update(
    _inputs.copyWith(years: _sanitize(raw, AppConstants.yearsInputCap)),
  );

  // Sliders (CAL-08) write the same text a user would type.
  void slideAmount(double value) => setAmount(SliderText.amount(value, _mode));

  void slideAnnualReturn(double value) =>
      setAnnualReturn(SliderText.annualReturn(value));

  void slideYears(double value) => setYears(SliderText.years(value));

  /// The controller never trusts the widget's input formatters: it trims
  /// and caps the length itself, so pasted or programmatic text is safe.
  static String _sanitize(String raw, int cap) {
    final value = raw.trim();
    return value.length > cap ? value.substring(0, cap) : value;
  }
}

final calculatorControllerProvider =
    NotifierProvider<CalculatorController, CalculatorFormState>(
      CalculatorController.new,
    );

/// The selected mode's inputs, validated and calculated (CAL-03 / CAL-04).
final calculatorEvaluationProvider = Provider<CalculatorEvaluation>((ref) {
  final mode = ref.watch(calculatorModeProvider);
  final inputs = ref.watch(
    calculatorControllerProvider.select((s) => s.inputsFor(mode)),
  );
  return CalculatorEvaluation.of(mode, inputs);
});
