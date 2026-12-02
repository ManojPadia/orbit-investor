import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'back_policy.dart';
import 'exit_confirm_dialog.dart';

/// Closes the app. A provider so widget tests can observe the exit instead of
/// calling the platform channel.
final appExitProvider = Provider<Future<void> Function()>(
  (ref) => SystemNavigator.pop,
);

/// A bottom-bar destination (NAV-01). Order here is the order on screen.
enum AppTab {
  home('Home', Icons.home_outlined, Icons.home),
  portfolio('Portfolio', Icons.pie_chart_outline, Icons.pie_chart),
  calculator('Calculator', Icons.calculate_outlined, Icons.calculate);

  const AppTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The signed-in scaffold: one navigator per tab plus the bottom bar.
///
/// All navigation state (selected tab, each tab's stack) lives in go_router's
/// [StatefulNavigationShell]; this widget only renders it and forwards taps.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// NAV-05: re-tapping the selected tab pops that tab back to its root.
  void _onTabSelected(int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );

  /// NAV-04. Runs only when the current tab is at its root: go_router offers
  /// Back to the tab's nested navigator first, which pops any sub-screen.
  Future<void> _onRootBack(BuildContext context, WidgetRef ref) async {
    switch (resolveRootBack(navigationShell.currentIndex)) {
      case RootBackAction.switchToHome:
        navigationShell.goBranch(homeTabIndex);
      case RootBackAction.confirmExit:
        final exit = ref.read(appExitProvider);
        if (await ExitConfirmDialog.show(context)) await exit();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      // The shell is the root route, so it never pops itself; Back is decided
      // in [_onRootBack] instead of closing the app straight away.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onRootBack(context, ref);
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          key: const Key('bottom_nav'),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onTabSelected,
          destinations: [
            for (final tab in AppTab.values)
              NavigationDestination(
                key: Key('tab_${tab.name}'),
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
