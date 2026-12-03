import '../entities/session.dart';

/// Authenticates the investor.
abstract interface class AuthRepository {
  /// Returns a session, or throws a `Failure`
  /// (`InvalidCredentialsFailure` for a wrong username/password).
  Future<Session> login({required String username, required String password});
}
