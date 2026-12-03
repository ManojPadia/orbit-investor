import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_keys.dart';
import '../core/constants/app_strings.dart';
import '../core/presentation/widgets/state_views.dart';
import 'routes.dart';

/// Shown for a location no route matches (a bad deep link, a mistyped path).
///
/// Replaces go_router's default error page, which prints the raw exception
/// text - the UI must only ever show friendly messages (brief COM-01).
class RouteNotFoundScreen extends StatelessWidget {
  const RouteNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: NotFoundView(
        title: AppStrings.pageNotFound,
        message: AppStrings.pageNotFoundMessage,
        backKey: AppKeys.routeNotFoundHome,
        backLabel: AppStrings.goHome,
        // Home is always safe: the auth redirect sends a signed-out user on
        // to the login screen.
        onBack: () => context.go(Routes.home),
      ),
    );
  }
}
