import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/calculator_mode.dart';

/// Which calculator is showing. Not auto-disposed, so the choice survives tab
/// switches (NAV-03), and other screens can preselect a mode: Home's empty
/// "My SIPs" state opens the Calculator in SIP mode (HOM-10).
class CalculatorModeController extends Notifier<CalculatorMode> {
  @override
  CalculatorMode build() => CalculatorMode.sip;

  void select(CalculatorMode mode) => state = mode;
}

final calculatorModeProvider =
    NotifierProvider<CalculatorModeController, CalculatorMode>(
      CalculatorModeController.new,
    );
