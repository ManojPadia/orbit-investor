import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/presentation/theme/app_theme.dart';

/// The slider half of a calculator input (CAL-08). No `divisions`: with up
/// to 9,999 steps (lumpsum) the tick marks would be a solid line. The
/// controller snaps each drag to the step instead (`SliderText`).
class SliderSpec {
  const SliderSpec({
    required this.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final Key key;
  final double value;
  final num min;
  final num max;
  final ValueChanged<double> onChanged;
}

/// One calculator input: label, numeric text field with its inline error
/// (CAL-03), and a slider kept in sync with the text (CAL-08).
///
/// The text lives in the calculator controller; this widget only owns the
/// [TextEditingController] and [FocusNode] and mirrors [text] into them
/// whenever it changes elsewhere (a slider drag, a mode switch).
class CalculatorInputField extends StatefulWidget {
  const CalculatorInputField({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.text,
    required this.error,
    required this.onChanged,
    required this.keyboardType,
    required this.inputFormatters,
    required this.slider,
    this.prefixText,
    this.suffixText,
  });

  final Key fieldKey;
  final String label;
  final String text;
  final String? error;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final SliderSpec slider;
  final String? prefixText;
  final String? suffixText;

  @override
  State<CalculatorInputField> createState() => _CalculatorInputFieldState();
}

class _CalculatorInputFieldState extends State<CalculatorInputField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );
  final FocusNode _focusNode = FocusNode();

  @override
  void didUpdateWidget(CalculatorInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slider = widget.slider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: widget.fieldKey,
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: TextInputAction.done,
          onChanged: widget.onChanged,
          onTapOutside: (_) => _focusNode.unfocus(),
          decoration: InputDecoration(
            prefixText: widget.prefixText,
            suffixText: widget.suffixText,
            errorText: widget.error,
          ),
        ),
        Slider(
          key: slider.key,
          value: slider.value,
          min: slider.min.toDouble(),
          max: slider.max.toDouble(),
          onChanged: slider.onChanged,
        ),
      ],
    );
  }
}
