import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/presentation/failure_messages.dart';

/// Brief 4.3: every failure the UI can see has a friendly message and a
/// Retry decision. Literals on purpose: a copy change must fail here.
void main() {
  const cases = <(Failure, String, bool)>[
    (
      NoInternetFailure(),
      'No internet connection. Check your connection and try again.',
      true,
    ),
    (
      TimeoutFailure(),
      'The request timed out. Please try again in a moment.',
      true,
    ),
    (
      ServerFailure(500),
      'Something went wrong on our side. Please try again later.',
      true,
    ),
    (
      NotFoundFailure(),
      'We could not find what you were looking for.',
      false,
    ),
    (InvalidCredentialsFailure(), 'Invalid username or password', false),
    (
      UnauthorizedFailure(),
      'Your session has expired. Please log in again.',
      false,
    ),
    (
      InvalidResponseFailure(),
      'We received an unexpected response. Please try again.',
      true,
    ),
    (UnknownFailure(), 'Something went wrong. Please try again.', true),
    (
      BadRequestFailure(422),
      'We could not process this request. Please check the details and try again.',
      false,
    ),
    (
      ForbiddenFailure(),
      'You do not have access to this information.',
      false,
    ),
    (
      TooManyRequestsFailure(),
      'Too many requests. Please wait a moment and try again.',
      true,
    ),
  ];

  for (final (error, message, retryable) in cases) {
    test('${error.runtimeType}: friendly message, retry $retryable', () {
      expect(error.userMessage, message);
      expect(error.isRetryable, retryable);
    });
  }
}
