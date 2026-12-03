import '../constants/app_strings.dart';
import '../domain/failures.dart';

/// The only place a [Failure] becomes text. The domain reports *what* went
/// wrong; wording is a presentation concern.
extension FailureMessage on Failure {
  /// A short, user-friendly message that is safe to show on screen.
  String get userMessage => switch (this) {
        NoInternetFailure() => AppStrings.errorNoInternet,
        TimeoutFailure() => AppStrings.errorTimeout,
        ServerFailure() => AppStrings.errorServer,
        NotFoundFailure() => AppStrings.errorNotFound,
        InvalidCredentialsFailure() => AppStrings.errorInvalidCredentials,
        UnauthorizedFailure() => AppStrings.errorSessionExpired,
        BadRequestFailure() => AppStrings.errorBadRequest,
        ForbiddenFailure() => AppStrings.errorForbidden,
        TooManyRequestsFailure() => AppStrings.errorTooManyRequests,
        InvalidResponseFailure() => AppStrings.errorInvalidResponse,
        UnknownFailure() => AppStrings.errorUnknown,
      };
}

/// User-safe text for any error that reaches the UI. Anything that is not a
/// [Failure] (a bug) gets the generic message, never its own text.
String userMessageFor(Object error) => error is Failure
    ? error.userMessage
    : const UnknownFailure().userMessage;
