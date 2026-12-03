import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../constants/app_constants.dart';
import '../domain/failures.dart';
import '../logging/app_logger.dart';

/// Maps anything thrown while calling an API into [Failure].
///
/// A `TypeError` here is a bug in the app's own code, not a bad response:
/// it becomes [UnknownFailure] and is logged as an error, instead of
/// being disguised as the server's fault. Failures while *parsing* a body
/// go through [mapParseError].
Failure mapError(Object error) {
  if (error is Failure) return error;
  if (error is DioException) return _mapDio(error);
  if (error is SocketException) return const NoInternetFailure();
  // Generated `fromJson` (checked mode) throws CheckedFromJsonException; a
  // bad date is a FormatException.
  if (error is CheckedFromJsonException || error is FormatException) {
    return const InvalidResponseFailure();
  }
  if (error is Error) {
    AppLogger.error('Programming error: ${error.runtimeType}');
  }
  return const UnknownFailure();
}

/// Maps a failure while turning a response body into models. Everything the
/// parser can throw (bad casts, missing fields, bad dates) means the body
/// did not match the contract, so it is always [InvalidResponseFailure].
Failure mapParseError(Object error) =>
    error is Failure ? error : const InvalidResponseFailure();

Failure _mapDio(DioException e) {
  // An interceptor may already have produced a typed error.
  final inner = e.error;
  if (inner is Failure) return inner;

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const TimeoutFailure();
    case DioExceptionType.connectionError:
      return const NoInternetFailure();
    case DioExceptionType.badResponse:
      return _mapStatus(e.response);
    case DioExceptionType.badCertificate:
    case DioExceptionType.cancel:
      return const UnknownFailure();
    case DioExceptionType.unknown:
      if (inner is SocketException) return const NoInternetFailure();
      if (inner is FormatException) return const InvalidResponseFailure();
      return const UnknownFailure();
  }
}

Failure _mapStatus(Response<dynamic>? response) {
  final status = response?.statusCode ?? 0;
  final code = _errorCode(response?.data);
  if (code == 'INVALID_CREDENTIALS') return const InvalidCredentialsFailure();
  if (status >= HttpStatusCode.serverErrorMin) return ServerFailure(status);
  return switch (status) {
    HttpStatusCode.unauthorized => const UnauthorizedFailure(),
    HttpStatusCode.forbidden => const ForbiddenFailure(),
    HttpStatusCode.notFound => const NotFoundFailure(),
    HttpStatusCode.tooManyRequests => const TooManyRequestsFailure(),
    HttpStatusCode.badRequest ||
    HttpStatusCode.conflict ||
    HttpStatusCode.unprocessableEntity => BadRequestFailure(status),
    _ => const UnknownFailure(),
  };
}

/// Reads `{"error": {"code": "..."}}` without trusting the body's shape.
String? _errorCode(Object? body) {
  if (body is Map) {
    final error = body['error'];
    if (error is Map && error['code'] is String) return error['code'] as String;
  }
  return null;
}
