import 'package:flutter/material.dart';

import '../../../core/widgets/placeholder_view.dart';

/// SCR-06 Scheme Details, pushed on the Portfolio tab's stack. Placeholder
/// until Phase 5.
class SchemeDetailsScreen extends StatelessWidget {
  const SchemeDetailsScreen({super.key, required this.schemeCode});

  final String schemeCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scheme Details')),
      body: const PlaceholderView(message: 'Scheme details arrive in Phase 5'),
    );
  }
}
