import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/network/api_exception.dart';

/// Brief 4.3: every failure the UI can see has a friendly message and a
/// Retry decision. Literals on purpose: a copy change must fail here.
void main() {
  const cases = <(ApiException, String, bool)>[
    (
      NoInternetException(),
      'No internet connection. Check your connection and try again.',
      true,
    ),
    (
      TimeoutException(),
      'The request timed out. Please try again in a moment.',
      true,
    ),
    (
      ServerException(500),
      'Something went wrong on our side. Please try again later.',
      true,
    ),
    (
      NotFoundException(),
      'We could not find what you were looking for.',
      false,
    ),
    (InvalidCredentialsException(), 'Invalid username or password', false),
    (
      UnauthorizedException(),
      'Your session has expired. Please log in again.',
      false,
    ),
    (
      InvalidResponseException(),
      'We received an unexpected response. Please try again.',
      true,
    ),
    (UnknownApiException(), 'Something went wrong. Please try again.', true),
    (
      BadRequestException(422),
      'We could not process this request. Please check the details and try again.',
      false,
    ),
    (
      ForbiddenException(),
      'You do not have access to this information.',
      false,
    ),
    (
      TooManyRequestsException(),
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
