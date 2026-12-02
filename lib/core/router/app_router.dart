import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const login = '/login';
  static const home = '/home';
  static const portfolio = '/portfolio';
  static const calculator = '/calculator';
}

/// The app router. Phase 0 only has a placeholder; the login route and the
/// three-tab shell (`StatefulShellRoute`) are added in phases 1 and 2.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const _SetupPlaceholder(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _SetupPlaceholder extends StatelessWidget {
  const _SetupPlaceholder();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Orbit Investor · project setup complete')),
      );
}
