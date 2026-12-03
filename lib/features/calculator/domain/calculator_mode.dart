import '../../../core/constants/app_constants.dart';

/// The two calculators on the Calculator tab (CAL-01), with each one's
/// amount range and default (CAL-02).
enum CalculatorMode {
  sip(
    amountMin: AppConstants.sipAmountMin,
    amountMax: AppConstants.sipAmountMax,
    amountDefault: AppConstants.sipAmountDefault,
    amountSliderStep: AppConstants.sipAmountSliderStep,
  ),
  lumpsum(
    amountMin: AppConstants.lumpsumAmountMin,
    amountMax: AppConstants.lumpsumAmountMax,
    amountDefault: AppConstants.lumpsumAmountDefault,
    amountSliderStep: AppConstants.lumpsumAmountSliderStep,
  );

  const CalculatorMode({
    required this.amountMin,
    required this.amountMax,
    required this.amountDefault,
    required this.amountSliderStep,
  });

  final int amountMin;
  final int amountMax;
  final int amountDefault;
  final int amountSliderStep;
}
