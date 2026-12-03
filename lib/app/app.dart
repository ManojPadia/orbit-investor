import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../core/presentation/lifecycle/app_lifecycle.dart';
import '../core/presentation/theme/app_theme.dart';
import '../core/presentation/widgets/privacy_cover.dart';
import 'router.dart';

class OrbitApp extends ConsumerWidget {
  const OrbitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AppLifecycleObserver(
        child: PrivacyCover(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
