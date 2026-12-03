import '../../../core/constants/app_constants.dart';
import 'calculator_mode.dart';

/// Why an amount is rejected (CAL-02 / CAL-03).
enum AmountError { required, notWhole, outOfRange }

/// Why an expected annual return is rejected.
enum AnnualReturnError { required, notNumber, tooPrecise, outOfRange }

/// Why a duration in years is rejected.
enum YearsError { required, notWhole, outOfRange }

/// Calculator input rules (CAL-02 / CAL-03). Pure Dart, unit-tested.
///
/// Each validator says what is wrong with [raw] (presentation words it), or
/// returns null when it is valid; each parser returns the value, or null
/// when it is not.
abstract final class CalculatorValidators {
  static final _wholeNumber = RegExp(r'^\d+$');

  /// Digits with at most one decimal point: `12`, `12.5`, `12.`, `.5`.
  static final _decimalNumber = RegExp(r'^(\d+\.?\d*|\.\d+)$');
  static const _decimalPoint = '.';

  /// Whole rupees within the mode's range.
  static AmountError? amount(String raw, CalculatorMode mode) {
    final value = raw.trim();
    if (value.isEmpty) return AmountError.required;
    if (!_wholeNumber.hasMatch(value)) return AmountError.notWhole;
    final amount = int.parse(value);
    if (amount < mode.amountMin || amount > mode.amountMax) {
      return AmountError.outOfRange;
    }
    return null;
  }

  /// 1–30 % with up to two decimal places.
  static AnnualReturnError? annualReturn(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return AnnualReturnError.required;
    if (!_decimalNumber.hasMatch(value)) return AnnualReturnError.notNumber;
    final point = value.indexOf(_decimalPoint);
    if (point >= 0 &&
        value.length - point - 1 > AppConstants.annualReturnMaxDecimals) {
      return AnnualReturnError.tooPrecise;
    }
    final rate = double.parse(value);
    if (rate < AppConstants.annualReturnMin ||
        rate > AppConstants.annualReturnMax) {
      return AnnualReturnError.outOfRange;
    }
    return null;
  }

  /// 1–40 whole years.
  static YearsError? years(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return YearsError.required;
    if (!_wholeNumber.hasMatch(value)) return YearsError.notWhole;
    final years = int.parse(value);
    if (years < AppConstants.yearsMin || years > AppConstants.yearsMax) {
      return YearsError.outOfRange;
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
