import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/constants/app_keys.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/placeholder_view.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/domain/session.dart';

/// SCR-02 Home tab root. Placeholder until Phase 3; already owns the logout
/// action and the entry to Transaction History (a Home sub-screen, NAV-02).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      sessionControllerProvider.select(
        (auth) => auth is Authenticated ? auth.session.investor.name : '',
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.greeting(name), overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: AppKeys.logout,
            tooltip: AppStrings.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(sessionControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: PlaceholderView(
        message: AppStrings.homePlaceholder,
        actionLabel: AppStrings.viewAllTransactions,
        actionKey: AppKeys.homeViewTransactions,
        onAction: () => context.go(Routes.transactions),
      ),
    );
  }
}
