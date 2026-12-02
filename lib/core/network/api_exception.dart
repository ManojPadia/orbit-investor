import '../constants/app_strings.dart';

/// Every failure that can reach the UI, as a closed set of cases.
///
/// Repositories never let a `DioException`, `FormatException` or `TypeError`
/// escape: they are mapped to one of these, and the UI only ever shows
/// [userMessage]. Raw exception text and stack traces are never displayed.
sealed class ApiException implements Exception {
  const ApiException();

  /// A short, user-friendly message that is safe to show on screen.
  String get userMessage;

  /// Whether retrying the same request can reasonably succeed.
  bool get isRetryable => true;
}

/// The device is offline or the server could not be reached.
final class NoInternetException extends ApiException {
  const NoInternetException();
  @override
  String get userMessage =>
      AppStrings.errorNoInternet;
}

/// The request took too long.
final class TimeoutException extends ApiException {
  const TimeoutException();
  @override
  String get userMessage =>
      AppStrings.errorTimeout;
}

/// The server failed (HTTP 5xx).
final class ServerException extends ApiException {
  const ServerException(this.statusCode);
  final int statusCode;
  @override
  String get userMessage =>
      AppStrings.errorServer;
}

/// The requested resource does not exist (HTTP 404).
final class NotFoundException extends ApiException {
  const NotFoundException();
  @override
  String get userMessage => AppStrings.errorNotFound;
  @override
  bool get isRetryable => false;
}

/// The username or password was wrong.
final class InvalidCredentialsException extends ApiException {
  const InvalidCredentialsException();
  @override
  String get userMessage => AppStrings.errorInvalidCredentials;
  @override
  bool get isRetryable => false;
}

/// The session token is missing, invalid or expired (HTTP 401).
final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
  @override
  String get userMessage => AppStrings.errorSessionExpired;
  @override
  bool get isRetryable => false;
}

/// The server answered, but the body was not what the app expects.
final class InvalidResponseException extends ApiException {
  const InvalidResponseException();
  @override
  String get userMessage =>
      AppStrings.errorInvalidResponse;
}

/// Anything else (a 4xx we do not model, a cancelled request, ...).
final class UnknownApiException extends ApiException {
  const UnknownApiException();
  @override
  String get userMessage => AppStrings.errorUnknown;
}
