/// The signed-in investor.
class Investor {
  const Investor({required this.investorId, required this.name});

  final String investorId;
  final String name;
}

/// An authenticated session: the bearer token, when it expires and who it
/// belongs to.
class Session {
  const Session({
    required this.token,
    required this.expiresAt,
    required this.investor,
  });

  final String token;
  final DateTime expiresAt;
  final Investor investor;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}

/// Where the user stands with authentication.
sealed class AuthState {
  const AuthState();
}

final class Authenticated extends AuthState {
  const Authenticated(this.session);
  final Session session;
}

final class Unauthenticated extends AuthState {
  const Unauthenticated({this.sessionExpired = false});

  /// True when the user was signed out because the token expired, so the
  /// login screen can explain why.
  final bool sessionExpired;
}
