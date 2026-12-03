import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../domain/calculator_mode.dart';
import '../calculator_messages.dart';
import '../providers/calculator_controller.dart';
import '../providers/calculator_mode_controller.dart';
import '../widgets/calculator_input_field.dart';
import '../widgets/calculator_results_card.dart';

/// SCR-07 Calculator tab root: SIP / Lumpsum returns calculator, entirely on
/// the device (CAL-01..08). Results update live as the inputs change.
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.calculatorTitle)),
      body: ListView(
        key: AppKeys.calculatorList,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const _ModeSelector(),
          const SizedBox(height: AppSpacing.xl),
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AmountInput(),
                SizedBox(height: AppSpacing.md),
                _AnnualReturnInput(),
                SizedBox(height: AppSpacing.md),
                _YearsInput(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const CalculatorResultsCard(),
          const SizedBox(height: AppSpacing.lg),
          // CAL-07: always visible, results or not.
          Text(
            AppStrings.calculatorDisclaimer,
            style: AppTextStyles.captionSecondary,
          ),
        ],
      ),
    );
  }
}

/// SIP / Lumpsum switch (CAL-01). Home's empty-SIPs action preselects SIP.
class _ModeSelector extends ConsumerWidget {
  const _ModeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(calculatorModeProvider);
    return SegmentedButton<CalculatorMode>(
      segments: [
        for (final m in CalculatorMode.values)
          ButtonSegment(
            value: m,
            label: Text(m.label, key: AppKeys.calculatorMode(m.name)),
          ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) =>
          ref.read(calculatorModeProvider.notifier).select(selection.first),
    );
  }
}

// Each input watches only its own slice of the evaluation, so typing in one
// field does not rebuild the others.

class _AmountInput extends ConsumerWidget {
  const _AmountInput();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (mode, text, error, sliderValue) = ref.watch(
      calculatorEvaluationProvider.select(
        (e) => (
          e.mode,
          e.inputs.amount,
          e.amountError?.message(e.mode),
          e.amountSliderValue,
        ),
      ),
    );
    final controller = ref.read(calculatorControllerProvider.notifier);
    return CalculatorInputField(
      fieldKey: AppKeys.calculatorAmount,
      label: mode.amountLabel,
      text: text,
      error: error,
      prefixText: AppStrings.rupeePrefix,
      onChanged: controller.setAmount,
      // CAL-02: whole rupees, digits only.
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(AppConstants.amountInputCap),
      ],
      slider: SliderSpec(
        key: AppKeys.calculatorAmountSlider,
        value: sliderValue,
        min: mode.amountMin,
        max: mode.amountMax,
        onChanged: controller.slideAmount,
      ),
    );
  }
}

class _AnnualReturnInput extends ConsumerWidget {
  const _AnnualReturnInput();

  /// Digits and the decimal point; anything else never reaches the field.
  /// A second point or a third decimal still can, and gets an inline message.
  static final _decimalChars = RegExp('[0-9.]');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (text, error, sliderValue) = ref.watch(
      calculatorEvaluationProvider.select(
        (e) => (
          e.inputs.annualReturn,
          e.annualReturnError?.message,
          e.annualReturnSliderValue,
        ),
      ),
    );
    final controller = ref.read(calculatorControllerProvider.notifier);
    return CalculatorInputField(
      fieldKey: AppKeys.calculatorAnnualReturn,
      label: AppStrings.calculatorAnnualReturn,
      text: text,
      error: error,
      suffixText: AppStrings.percentSuffix,
      onChanged: controller.setAnnualReturn,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(_decimalChars),
        LengthLimitingTextInputFormatter(AppConstants.annualReturnInputCap),
      ],
      slider: SliderSpec(
        key: AppKeys.calculatorAnnualReturnSlider,
        value: sliderValue,
        min: AppConstants.annualReturnMin,
        max: AppConstants.annualReturnMax,
        onChanged: controller.slideAnnualReturn,
      ),
    );
  }
}

class _YearsInput extends ConsumerWidget {
  const _YearsInput();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (text, error, sliderValue) = ref.watch(
      calculatorEvaluationProvider.select(
        (e) => (e.inputs.years, e.yearsError?.message, e.yearsSliderValue),
      ),
    );
    final controller = ref.read(calculatorControllerProvider.notifier);
    return CalculatorInputField(
      fieldKey: AppKeys.calculatorYears,
      label: AppStrings.calculatorYears,
      text: text,
      error: error,
      suffixText: AppStrings.yearsSuffix,
      onChanged: controller.setYears,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(AppConstants.yearsInputCap),
      ],
      slider: SliderSpec(
        key: AppKeys.calculatorYearsSlider,
        value: sliderValue,
        min: AppConstants.yearsMin,
        max: AppConstants.yearsMax,
        onChanged: controller.slideYears,
      ),
    );
  }
}
