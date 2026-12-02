import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/json/json_reader.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/providers.dart';
import '../domain/session.dart';

/// Talks to the authentication endpoint.
abstract interface class AuthRepository {
  /// Returns a session, or throws an `ApiException`
  /// (`InvalidCredentialsException` for a wrong username/password).
  Future<Session> login({required String username, required String password});
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<Session> login({required String username, required String password}) =>
      _api.post(
        ApiEndpoints.login,
        data: {'username': username, 'password': password},
        parse: (body) => Session.fromJson(asJsonObject(body)),
      );
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);
