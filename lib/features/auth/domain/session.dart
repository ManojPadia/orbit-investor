import '../../../core/json/json_reader.dart';

class Investor {
  const Investor({required this.investorId, required this.name});

  factory Investor.fromJson(Map<String, dynamic> json) => Investor(
        investorId: json.str('investorId'),
        name: json.str('name'),
      );

  final String investorId;
  final String name;

  Map<String, dynamic> toJson() => {'investorId': investorId, 'name': name};
}

/// An authenticated session returned by `POST /auth/login`.
class Session {
  const Session({
    required this.token,
    required this.expiresAt,
    required this.investor,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        token: json.str('token'),
        expiresAt: json.date('expiresAt'),
        investor: Investor.fromJson(json.obj('investor')),
      );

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
