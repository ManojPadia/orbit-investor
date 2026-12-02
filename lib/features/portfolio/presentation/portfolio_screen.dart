import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/constants/app_keys.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/placeholder_view.dart';

/// SCR-05 Portfolio tab root. Placeholder until Phase 5.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  /// Opaque code used only to preview the details route until real data lands.
  static const _previewSchemeCode = 'preview';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.portfolioTitle)),
      body: PlaceholderView(
        message: AppStrings.portfolioPlaceholder,
        actionLabel: AppStrings.openScheme,
        actionKey: AppKeys.portfolioOpenScheme,
        onAction: () => context.go(Routes.schemeDetails(_previewSchemeCode)),
      ),
    );
  }
}
