import 'package:flutter/material.dart';

import '../../../core/widgets/placeholder_view.dart';

/// SCR-07 Calculator tab root. Placeholder until Phase 6; its inputs will live
/// in a kept-alive controller so they survive tab switches (NAV-03).
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: const PlaceholderView(message: 'SIP / lumpsum calculator arrives in Phase 6'),
    );
  }
}
