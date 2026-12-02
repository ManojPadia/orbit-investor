import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/application/session_controller.dart';
import '../features/auth/domain/session.dart';
import '../features/auth/presentation/login_screen.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const login = '/login';
  static const home = '/home';
  static const portfolio = '/portfolio';
  static const calculator = '/calculator';
}

/// The app router.
///
/// Auth is enforced by a single redirect driven by [sessionControllerProvider]:
/// signed-out users always land on `/login`; signing in (or a session restored
/// at startup) goes to `/home`. `redirect` *replaces* the location, so after
/// login the back button cannot return to the login screen (LGN-07), and after
/// logout or session expiry it cannot return into the app.
final routerProvider = Provider<GoRouter>((ref) {
  final authChanges = ValueNotifier<AuthState>(ref.read(sessionControllerProvider));
  ref
    ..listen(sessionControllerProvider, (_, next) => authChanges.value = next)
    ..onDispose(authChanges.dispose);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: authChanges,
    redirect: (context, state) {
      final signedIn = authChanges.value is Authenticated;
      final atLogin = state.matchedLocation == Routes.login;
      if (!signedIn) return atLogin ? null : Routes.login;
      if (atLogin) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      // Phase 2 replaces this with the three-tab StatefulShellRoute.
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const _HomePlaceholder(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _HomePlaceholder extends ConsumerWidget {
  const _HomePlaceholder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(sessionControllerProvider);
    final name = auth is Authenticated ? auth.session.investor.name : '';
    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, $name'),
        actions: [
          IconButton(
            key: const Key('logout'),
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Home dashboard arrives in Phase 3',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
