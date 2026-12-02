import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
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
        title: Text('Hello, $name', overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: const Key('logout'),
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(sessionControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: PlaceholderView(
        message: 'Home dashboard arrives in Phase 3',
        actionLabel: 'View all transactions',
        actionKey: const Key('home_view_transactions'),
        onAction: () => context.go(Routes.transactions),
      ),
    );
  }
}
