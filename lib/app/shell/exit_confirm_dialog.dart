import 'package:flutter/material.dart';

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
      title: const Text('Exit Orbit Investor?'),
      content: const Text('Are you sure you want to close the app?'),
      actions: [
        TextButton(
          key: const Key('exit_cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        // TextButton, not FilledButton: the app's FilledButton theme is
        // full-width (form submit buttons) and would wrap onto its own row.
        TextButton(
          key: const Key('exit_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Exit'),
        ),
      ],
    );
  }
}
