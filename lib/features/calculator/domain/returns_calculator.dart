import 'dart:math' as math;

import 'calculator_mode.dart';

/// The three figures the calculator shows (CAL-04). Full double precision:
/// rounding to the rupee happens only when they are displayed (`Fmt.rupees`).
class CalculationResult {
  const CalculationResult({required this.invested, required this.maturity});

  final double invested;
  final double maturity;

  double get estimatedReturns => maturity - invested;

  @override
  bool operator ==(Object other) =>
      other is CalculationResult &&
      other.invested == invested &&
      other.maturity == maturity;

  @override
  int get hashCode => Object.hash(invested, maturity);
}

/// SIP and lumpsum maturity maths (CAL-04 / CAL-05). Pure Dart, no Flutter,
/// so it is unit-tested against the brief's reference cases (CAL-06).
abstract final class ReturnsCalculator {
  static const _monthsPerYear = 12;

  /// r% a year as a fraction: 12 → 0.12.
  static const _percent = 100;

  /// Future value of a monthly annuity due: each instalment is invested at
  /// the start of the month.
  /// M = P × [((1 + i)^n − 1) / i] × (1 + i), i = r / 1200, n = years × 12.
  static CalculationResult sip({
    required double monthlyAmount,
    required double annualReturnPercent,
    required int years,
  }) {
    final i = annualReturnPercent / (_percent * _monthsPerYear);
    final n = years * _monthsPerYear;
    final growth = math.pow(1 + i, n).toDouble();
    return CalculationResult(
      invested: monthlyAmount * n,
      maturity: monthlyAmount * ((growth - 1) / i) * (1 + i),
    );
  }

  /// Annual compounding: M = P × (1 + r / 100)^t.
  static CalculationResult lumpsum({
    required double amount,
    required double annualReturnPercent,
    required int years,
  }) {
    final growth = math.pow(1 + annualReturnPercent / _percent, years);
    return CalculationResult(invested: amount, maturity: amount * growth);
  }

  static CalculationResult calculate(
    CalculatorMode mode, {
    required double amount,
    required double annualReturnPercent,
    required int years,
  }) => switch (mode) {
    CalculatorMode.sip => sip(
      monthlyAmount: amount,
      annualReturnPercent: annualReturnPercent,
      years: years,
    ),
    CalculatorMode.lumpsum => lumpsum(
      amount: amount,
      annualReturnPercent: annualReturnPercent,
      years: years,
    ),
  };
}
