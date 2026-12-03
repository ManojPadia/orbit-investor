import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/lifecycle/app_lifecycle.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../data/auth_interceptor.dart';
import '../data/session_storage.dart';
import '../domain/session.dart';

/// The session restored from secure storage at startup (null if none).
/// Overridden in `main()` after reading the keystore.
final initialSessionProvider = Provider<Session?>((ref) => null);

/// Single source of truth for "who is signed in". The router listens to it
/// to decide between the login screen and the app.
class SessionController extends Notifier<AuthState> {
  Timer? _expiryTimer;

  DateTime _now() => ref.read(clockProvider)();

  @override
  AuthState build() {
    ref
      ..onDispose(() => _expiryTimer?.cancel())
      // A Timer does not fire while the OS has the app suspended, so a
      // session can expire in the background. Check again on every return
      // to the foreground, before the user sees stale data.
      ..listen(appLifecycleProvider, (previous, next) {
        if (next == AppLifecycleState.resumed) _expireIfPast();
      });
    final restored = ref.read(initialSessionProvider);
    if (restored == null) return const Unauthenticated();
    if (restored.isExpiredAt(_now())) {
      // A stale session from a previous run: drop it quietly, with the
      // cached financial data it was allowed to see (brief 4.4).
      unawaited(ref.read(sessionStorageProvider).clear());
      unawaited(ref.read(cacheStoreProvider).clear());
      return const Unauthenticated(sessionExpired: true);
    }
    _scheduleExpiry(restored);
    return Authenticated(restored);
  }

  Session? get session => switch (state) {
        Authenticated(:final session) => session,
        Unauthenticated() => null,
      };

  /// A fresh login always starts from an empty offline cache, so whatever
  /// is left from an earlier session (e.g. its storage was unreadable at
  /// startup) can never be shown to this user as "offline data".
  Future<void> signIn(Session session) async {
    await ref.read(cacheStoreProvider).clear();
    await ref.read(sessionStorageProvider).save(session);
    _scheduleExpiry(session);
    state = Authenticated(session);
  }

  /// User-initiated logout: forget the token and wipe the offline cache.
  Future<void> logout() => _signOut(expired: false);

  /// The token expired or the server rejected it.
  Future<void> expire() async {
    if (state is Unauthenticated) return; // already handled
    await _signOut(expired: true);
  }

  Future<void> _signOut({required bool expired}) async {
    _expiryTimer?.cancel();
    state = Unauthenticated(sessionExpired: expired);
    await ref.read(sessionStorageProvider).clear();
    await ref.read(cacheStoreProvider).clear();
  }

  void _expireIfPast() {
    final current = session;
    if (current != null && current.isExpiredAt(_now())) unawaited(expire());
  }

  /// Signs the user out when the token expires, even if they are idle.
  void _scheduleExpiry(Session session) {
    _expiryTimer?.cancel();
    final remaining = session.expiresAt.difference(_now());
    _expiryTimer = Timer(
      remaining.isNegative ? Duration.zero : remaining,
      () => unawaited(expire()),
    );
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, AuthState>(SessionController.new);

/// The current session, or null when signed out. Data providers watch it, so
/// every login (even the same investor again) starts from fresh data and a
/// different user never sees the previous user's.
final currentSessionProvider = Provider<Session?>(
  (ref) => switch (ref.watch(sessionControllerProvider)) {
    Authenticated(:final session) => session,
    Unauthenticated() => null,
  },
);

/// For data providers: watches the session and throws when signed out, so a
/// provider rebuilt by logout never sends a request without a session (the
/// router is already leaving the screen).
void requireSignedIn(Ref ref) {
  if (ref.watch(currentSessionProvider) == null) {
    throw const UnauthorizedException();
  }
}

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
