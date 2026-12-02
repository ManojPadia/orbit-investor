import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/placeholder_view.dart';

/// SCR-06 Scheme Details, pushed on the Portfolio tab's stack. Placeholder
/// until Phase 5.
class SchemeDetailsScreen extends StatelessWidget {
  const SchemeDetailsScreen({super.key, required this.schemeCode});

  final String schemeCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.schemeDetailsTitle)),
      body: const PlaceholderView(
        message: AppStrings.schemeDetailsPlaceholder,
      ),
    );
  }
}
