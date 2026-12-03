import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/calculator/presentation/providers/calculator_mode_controller.dart';

void main() {
  test('starts in SIP mode and switches on select', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(calculatorModeProvider), CalculatorMode.sip);
    c.read(calculatorModeProvider.notifier).select(CalculatorMode.lumpsum);
    expect(c.read(calculatorModeProvider), CalculatorMode.lumpsum);
  });
}
