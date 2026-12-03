/// Every failure the domain can report, as a closed set of cases.
///
/// The data layer never lets a `DioException`, `FormatException` or
/// `TypeError` escape: it maps them to one of these. Failures carry no
/// user-facing text; presentation turns each case into a message
/// (`core/presentation/failure_messages.dart`), so raw exception text and
/// stack traces are never displayed.
sealed class Failure implements Exception {
  const Failure();

  /// Whether retrying the same request can reasonably succeed.
  bool get isRetryable => true;
}

/// The device is offline or the server could not be reached.
final class NoInternetFailure extends Failure {
  const NoInternetFailure();
}

/// The request took too long.
final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// The server failed (HTTP 5xx).
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);
  final int statusCode;
}

/// The requested resource does not exist (HTTP 404).
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
  @override
  bool get isRetryable => false;
}

/// The username or password was wrong.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure();
  @override
  bool get isRetryable => false;
}

/// The session token is missing, invalid or expired (HTTP 401).
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
  @override
  bool get isRetryable => false;
}

/// The server refused the request as invalid (HTTP 400, 409, 422). Sending
/// the same request again will fail the same way.
final class BadRequestFailure extends Failure {
  const BadRequestFailure(this.statusCode);
  final int statusCode;
  @override
  bool get isRetryable => false;
}

/// Signed in, but not allowed to see this resource (HTTP 403). Unlike 401,
/// the session is still valid, so the user is not signed out.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure();
  @override
  bool get isRetryable => false;
}

/// Rate-limited (HTTP 429): retrying after a short wait can succeed.
final class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure();
}

/// The server answered, but the body was not what the app expects.
final class InvalidResponseFailure extends Failure {
  const InvalidResponseFailure();
}

/// Anything else (an unmodelled status, a cancelled request, a bug in the
/// app's own code).
final class UnknownFailure extends Failure {
  const UnknownFailure();
}
