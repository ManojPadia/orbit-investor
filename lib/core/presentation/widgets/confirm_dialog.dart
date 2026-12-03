import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';

/// A yes/no question before an action the user cannot simply undo (leaving
/// the app, logging out).
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.confirmKey,
    this.cancelKey,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final Key? confirmKey;
  final Key? cancelKey;

  /// Shows [dialog]; `true` only when the user confirms.
  static Future<bool> show(BuildContext context, Widget dialog) async =>
      await showDialog<bool>(context: context, builder: (_) => dialog) ??
      false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          key: cancelKey,
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.cancel),
        ),
        // TextButton, not FilledButton: the app's FilledButton theme is
        // full-width (form submit buttons) and would wrap onto its own row.
        TextButton(
          key: confirmKey,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
