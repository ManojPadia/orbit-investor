import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/widgets/placeholder_view.dart';

/// SCR-05 Portfolio tab root. Placeholder until Phase 5.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  /// Opaque code used only to preview the details route until real data lands.
  static const _previewSchemeCode = 'preview';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio')),
      body: PlaceholderView(
        message: 'Portfolio holdings arrive in Phase 5',
        actionLabel: 'Open a scheme',
        actionKey: const Key('portfolio_open_scheme'),
        onAction: () => context.go(Routes.schemeDetails(_previewSchemeCode)),
      ),
    );
  }
}
