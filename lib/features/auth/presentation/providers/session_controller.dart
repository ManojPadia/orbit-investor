import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/failures.dart';
import '../../../../core/domain/usecase.dart';
import '../../../../core/presentation/lifecycle/app_lifecycle.dart';
import '../../../../core/providers.dart';
import '../../di.dart';
import '../../domain/entities/session.dart';

/// The session restored from secure storage at startup (null if none).
/// Overridden in `main()` with the result of `RestoreSession`.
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
      unawaited(ref.read(endSessionProvider)(const NoParams()));
      return const Unauthenticated(sessionExpired: true);
    }
    _scheduleExpiry(restored);
    return Authenticated(restored);
  }

  Session? get session => switch (state) {
        Authenticated(:final session) => session,
        Unauthenticated() => null,
      };

  Future<void> signIn(Session session) async {
    await ref.read(startSessionProvider)(session);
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
    await ref.read(endSessionProvider)(const NoParams());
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
    throw const UnauthorizedFailure();
  }
}
