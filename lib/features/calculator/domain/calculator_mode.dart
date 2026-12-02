import '../../../core/constants/app_strings.dart';

/// The two calculators on the Calculator tab (CAL-01).
enum CalculatorMode {
  sip(AppStrings.calculatorModeSip),
  lumpsum(AppStrings.calculatorModeLumpsum);

  const CalculatorMode(this.label);
  final String label;
}
