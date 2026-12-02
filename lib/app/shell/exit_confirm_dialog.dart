import 'package:flutter/material.dart';
import '../../core/constants/app_keys.dart';
import '../../core/constants/app_strings.dart';

/// NAV-04: asked when Back is pressed on the Home tab's root screen.
class ExitConfirmDialog extends StatelessWidget {
  const ExitConfirmDialog({super.key});

  /// Shows the dialog; `true` only when the user confirms the exit.
  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => const ExitConfirmDialog(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.exitTitle),
      content: const Text(AppStrings.exitMessage),
      actions: [
        TextButton(
          key: AppKeys.exitCancel,
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.cancel),
        ),
        // TextButton, not FilledButton: the app's FilledButton theme is
        // full-width (form submit buttons) and would wrap onto its own row.
        TextButton(
          key: AppKeys.exitConfirm,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(AppStrings.exitConfirm),
        ),
      ],
    );
  }
}
