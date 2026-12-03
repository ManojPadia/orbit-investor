import '../../../../core/data/json_reader.dart';
import '../../../../core/data/network/api_client.dart';
import '../../../../core/data/network/api_endpoints.dart';
import '../models/session_model.dart';

/// `POST /auth/login`.
abstract interface class AuthRemoteDataSource {
  /// Throws a `Failure` (`InvalidCredentialsFailure` for a wrong password).
  Future<SessionModel> login({
    required String username,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<SessionModel> login({
    required String username,
    required String password,
  }) =>
      // Credentials go only in the body, never the URL (brief 4.4).
      _api.post(
        ApiEndpoints.login,
        data: {'username': username, 'password': password},
        parse: (body) => SessionModel.fromJson(asJsonObject(body)),
      );
}
