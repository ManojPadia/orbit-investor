import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/placeholder_view.dart';

/// SCR-04 Transaction Details, pushed on the Home tab's stack. Placeholder
/// until Phase 4.
class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.transactionDetailsTitle)),
      body: const PlaceholderView(
        message: AppStrings.transactionDetailsPlaceholder,
      ),
    );
  }
}
