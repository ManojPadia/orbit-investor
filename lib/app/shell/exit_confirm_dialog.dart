import 'package:flutter/material.dart';

import '../../core/constants/app_keys.dart';
import '../../core/constants/app_strings.dart';
import '../../core/presentation/widgets/confirm_dialog.dart';

/// NAV-04: asked when Back is pressed on the Home tab's root screen.
class ExitConfirmDialog extends StatelessWidget {
  const ExitConfirmDialog({super.key});

  /// Shows the dialog; `true` only when the user confirms the exit.
  static Future<bool> show(BuildContext context) =>
      ConfirmDialog.show(context, const ExitConfirmDialog());

  @override
  Widget build(BuildContext context) => const ConfirmDialog(
        title: AppStrings.exitTitle,
        message: AppStrings.exitMessage,
        confirmLabel: AppStrings.exitConfirm,
        cancelKey: AppKeys.exitCancel,
        confirmKey: AppKeys.exitConfirm,
      );
}
