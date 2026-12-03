import '../../../core/constants/app_strings.dart';
import '../../../core/presentation/format/formatters.dart';
import '../domain/calculator_mode.dart';
import '../domain/calculator_validators.dart';

/// CAL-01: each calculator's tab and amount field label.
extension CalculatorModeLabels on CalculatorMode {
  String get label => switch (this) {
    CalculatorMode.sip => AppStrings.calculatorModeSip,
    CalculatorMode.lumpsum => AppStrings.calculatorModeLumpsum,
  };

  /// Monthly for SIP, one-time for lumpsum.
  String get amountLabel => switch (this) {
    CalculatorMode.sip => AppStrings.calculatorAmountSip,
    CalculatorMode.lumpsum => AppStrings.calculatorAmountLumpsum,
  };
}

/// CAL-03: the inline messages, in the brief's wording.
extension AmountErrorMessage on AmountError {
  String message(CalculatorMode mode) => switch (this) {
    AmountError.required => AppStrings.amountRequired,
    AmountError.notWhole => AppStrings.amountNotWhole,
    AmountError.outOfRange => AppStrings.amountOutOfRange(
      Fmt.rupees(mode.amountMin.toDouble()),
      Fmt.rupees(mode.amountMax.toDouble()),
    ),
  };
}

extension AnnualReturnErrorMessage on AnnualReturnError {
  String get message => switch (this) {
    AnnualReturnError.required => AppStrings.annualReturnRequired,
    AnnualReturnError.notNumber => AppStrings.annualReturnNotNumber,
    AnnualReturnError.tooPrecise => AppStrings.annualReturnTooPrecise,
    AnnualReturnError.outOfRange => AppStrings.annualReturnOutOfRange,
  };
}

extension YearsErrorMessage on YearsError {
  String get message => switch (this) {
    YearsError.required => AppStrings.yearsRequired,
    YearsError.notWhole => AppStrings.yearsNotWhole,
    YearsError.outOfRange => AppStrings.yearsOutOfRange,
  };
}
