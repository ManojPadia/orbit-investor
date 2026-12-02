import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';

/// The two calculators on the Calculator tab (CAL-01), with each one's
/// amount range and default (CAL-02).
enum CalculatorMode {
  sip(
    label: AppStrings.calculatorModeSip,
    amountLabel: AppStrings.calculatorAmountSip,
    amountMin: AppConstants.sipAmountMin,
    amountMax: AppConstants.sipAmountMax,
    amountDefault: AppConstants.sipAmountDefault,
    amountSliderStep: AppConstants.sipAmountSliderStep,
  ),
  lumpsum(
    label: AppStrings.calculatorModeLumpsum,
    amountLabel: AppStrings.calculatorAmountLumpsum,
    amountMin: AppConstants.lumpsumAmountMin,
    amountMax: AppConstants.lumpsumAmountMax,
    amountDefault: AppConstants.lumpsumAmountDefault,
    amountSliderStep: AppConstants.lumpsumAmountSliderStep,
  );

  const CalculatorMode({
    required this.label,
    required this.amountLabel,
    required this.amountMin,
    required this.amountMax,
    required this.amountDefault,
    required this.amountSliderStep,
  });

  final String label;

  /// Monthly for SIP, one-time for lumpsum.
  final String amountLabel;
  final int amountMin;
  final int amountMax;
  final int amountDefault;
  final int amountSliderStep;
}
