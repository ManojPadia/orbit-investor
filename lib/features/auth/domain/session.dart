import 'package:json_annotation/json_annotation.dart';

part 'session.g.dart';

// toJson: the investor is persisted alongside the session token.
@JsonSerializable(createToJson: true)
class Investor {
  const Investor({required this.investorId, required this.name});

  factory Investor.fromJson(Map<String, dynamic> json) =>
      _$InvestorFromJson(json);

  final String investorId;
  final String name;

  Map<String, dynamic> toJson() => _$InvestorToJson(this);
}

/// An authenticated session returned by `POST /auth/login`.
@JsonSerializable()
class Session {
  const Session({
    required this.token,
    required this.expiresAt,
    required this.investor,
  });

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);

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
