import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_keys.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/placeholder_view.dart';
import '../application/calculator_mode_controller.dart';
import '../domain/calculator_mode.dart';

/// SCR-07 Calculator tab root. The SIP / Lumpsum switch is live (Home's empty
/// SIP state preselects SIP, HOM-10); the calculator itself lands in Phase 6.
class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(calculatorModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.calculatorTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: SegmentedButton<CalculatorMode>(
              segments: [
                for (final m in CalculatorMode.values)
                  ButtonSegment(
                    value: m,
                    label: Text(m.label, key: AppKeys.calculatorMode(m.name)),
                  ),
              ],
              selected: {mode},
              onSelectionChanged: (selection) => ref
                  .read(calculatorModeProvider.notifier)
                  .select(selection.first),
            ),
          ),
          const Expanded(
            child: PlaceholderView(message: AppStrings.calculatorPlaceholder),
          ),
        ],
      ),
    );
  }
}
