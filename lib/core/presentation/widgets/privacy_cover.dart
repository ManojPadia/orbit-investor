import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_dimens.dart';
import '../../constants/app_keys.dart';
import '../lifecycle/app_lifecycle.dart';
import '../theme/app_theme.dart';

/// Hides the screen whenever the app is not in the foreground, so the app
/// switcher snapshot (taken as the app goes inactive) never shows portfolio
/// values, holdings or transactions (brief 4.4).
class PrivacyCover extends ConsumerWidget {
  const PrivacyCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(
      appLifecycleProvider.select((s) => s != AppLifecycleState.resumed),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (hidden)
          const ColoredBox(
            key: AppKeys.privacyCover,
            color: AppColors.navy,
            child: Center(
              child: Icon(
                Icons.lock_outline,
                size: AppSizes.iconXl,
                color: AppColors.onNavy,
              ),
            ),
          ),
      ],
    );
  }
}
