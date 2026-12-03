import 'package:dio/dio.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/network/api_endpoints.dart';
import '../../../../core/domain/failures.dart';

/// Attaches the session token and handles session expiry.
///
/// - Adds `Authorization: Bearer <token>` to every request except login.
/// - If the token has already expired, fails the request locally with
///   [UnauthorizedFailure] instead of sending it.
/// - A 401 from any endpoint other than login means the session is no longer
///   valid: [onSessionExpired] signs the user out (the router then shows the
///   login screen with a "session expired" message).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._readSession,
    required this._onSessionExpired,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Returns the current token and its expiry, or null when signed out.
  final ({String token, DateTime expiresAt})? Function() _readSession;
  final void Function() _onSessionExpired;
  final DateTime Function() _clock;

  bool _isLogin(RequestOptions o) => o.path == ApiEndpoints.login;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_isLogin(options)) return handler.next(options);

    final session = _readSession();
    if (session == null || !_clock().isBefore(session.expiresAt)) {
      _onSessionExpired();
      return handler.reject(
        DioException(
          requestOptions: options,
          error: const UnauthorizedFailure(),
        ),
      );
    }
    options.headers['Authorization'] = 'Bearer ${session.token}';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == HttpStatusCode.unauthorized && !_isLogin(err.requestOptions)) {
      _onSessionExpired();
    }
    handler.next(err);
  }
}
