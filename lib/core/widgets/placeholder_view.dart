import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import '../theme/app_theme.dart';

/// Body for screens whose content arrives in a later phase. Scrolls, so it
/// never overflows at large text scales, and can offer one navigation action.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({
    super.key,
    required this.message,
    this.actionLabel,
    this.actionKey,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton(
                key: actionKey,
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
