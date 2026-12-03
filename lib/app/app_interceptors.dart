import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../features/auth/data/datasources/auth_interceptor.dart';
import '../features/auth/presentation/providers/session_controller.dart';

// App-level composition: the auth interceptor (data) needs the live session
// (presentation state). Only the app layer may know both, so the wiring
// lives here instead of in either layer.

/// The auth interceptor reads the session lazily (inside callbacks), so the
/// Dio client and the session controller do not depend on each other at
/// build time.
final authInterceptorProvider = Provider<Interceptor>(
  (ref) => AuthInterceptor(
    clock: ref.watch(clockProvider),
    readSession: () {
      final s = ref.read(sessionControllerProvider.notifier).session;
      return s == null ? null : (token: s.token, expiresAt: s.expiresAt);
    },
    onSessionExpired: () =>
        unawaited(ref.read(sessionControllerProvider.notifier).expire()),
  ),
);

/// Registers the auth interceptor on the shared Dio client.
final appInterceptorsOverride = extraInterceptorsProvider.overrideWith(
  (ref) => [ref.watch(authInterceptorProvider)],
);
