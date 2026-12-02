import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/format/formatters.dart';
import 'calculator_mode.dart';

/// Calculator input rules (CAL-02 / CAL-03). Pure Dart, unit-tested.
///
/// Each validator returns the inline message for [raw], or null when it is
/// valid; each parser returns the value, or null when it is not.
abstract final class CalculatorValidators {
  static final _wholeNumber = RegExp(r'^\d+$');

  /// Digits with at most one decimal point: `12`, `12.5`, `12.`, `.5`.
  static final _decimalNumber = RegExp(r'^(\d+\.?\d*|\.\d+)$');
  static const _decimalPoint = '.';

  /// Whole rupees within the mode's range.
  static String? amount(String raw, CalculatorMode mode) {
    final value = raw.trim();
    if (value.isEmpty) return AppStrings.amountRequired;
    if (!_wholeNumber.hasMatch(value)) return AppStrings.amountNotWhole;
    final amount = int.parse(value);
    if (amount < mode.amountMin || amount > mode.amountMax) {
      return AppStrings.amountOutOfRange(
        Fmt.rupees(mode.amountMin.toDouble()),
        Fmt.rupees(mode.amountMax.toDouble()),
      );
    }
    return null;
  }

  /// 1–30 % with up to two decimal places.
  static String? annualReturn(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return AppStrings.annualReturnRequired;
    if (!_decimalNumber.hasMatch(value)) {
      return AppStrings.annualReturnNotNumber;
    }
    final point = value.indexOf(_decimalPoint);
    if (point >= 0 &&
        value.length - point - 1 > AppConstants.annualReturnMaxDecimals) {
      return AppStrings.annualReturnTooPrecise;
    }
    final rate = double.parse(value);
    if (rate < AppConstants.annualReturnMin ||
        rate > AppConstants.annualReturnMax) {
      return AppStrings.annualReturnOutOfRange;
    }
    return null;
  }

  /// 1–40 whole years.
  static String? years(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return AppStrings.yearsRequired;
    if (!_wholeNumber.hasMatch(value)) return AppStrings.yearsNotWhole;
    final years = int.parse(value);
    if (years < AppConstants.yearsMin || years > AppConstants.yearsMax) {
      return AppStrings.yearsOutOfRange;
    }
    return null;
  }

  static int? parseAmount(String raw, CalculatorMode mode) =>
      amount(raw, mode) == null ? int.parse(raw.trim()) : null;

  static double? parseAnnualReturn(String raw) =>
      annualReturn(raw) == null ? double.parse(raw.trim()) : null;

  static int? parseYears(String raw) =>
      years(raw) == null ? int.parse(raw.trim()) : null;
}
