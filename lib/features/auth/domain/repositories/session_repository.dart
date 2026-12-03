import '../entities/session.dart';

/// Keeps the session on the device between launches (brief 4.4).
abstract interface class SessionRepository {
  /// Starts [session]: wipes any offline data left from an earlier session,
  /// then persists the new one. The password is never stored.
  Future<void> start(Session session);

  /// The saved session, or null when there is none or it is unreadable.
  /// Never throws: a broken keystore reads as signed out.
  Future<Session?> restore();

  /// Ends the session: forgets the token and every piece of financial data
  /// cached while it was active.
  Future<void> end();
}
