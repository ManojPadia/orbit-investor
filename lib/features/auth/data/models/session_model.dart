import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/session.dart';

part 'session_model.g.dart';

/// `investor` as returned by `POST /auth/login`. toJson: it is also persisted
/// next to the token in the keystore.
@JsonSerializable(createToJson: true)
class InvestorModel {
  const InvestorModel({required this.investorId, required this.name});

  factory InvestorModel.fromJson(Map<String, dynamic> json) =>
      _$InvestorModelFromJson(json);

  factory InvestorModel.fromEntity(Investor investor) =>
      InvestorModel(investorId: investor.investorId, name: investor.name);

  final String investorId;
  final String name;

  Map<String, dynamic> toJson() => _$InvestorModelToJson(this);

  Investor toEntity() => Investor(investorId: investorId, name: name);
}

/// The body of `POST /auth/login`.
@JsonSerializable()
class SessionModel {
  const SessionModel({
    required this.token,
    required this.expiresAt,
    required this.investor,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionModelFromJson(json);

  factory SessionModel.fromEntity(Session session) => SessionModel(
        token: session.token,
        expiresAt: session.expiresAt,
        investor: InvestorModel.fromEntity(session.investor),
      );

  final String token;
  final DateTime expiresAt;
  final InvestorModel investor;

  Session toEntity() => Session(
        token: token,
        expiresAt: expiresAt,
        investor: investor.toEntity(),
      );
}
