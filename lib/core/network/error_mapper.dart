import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../constants/app_constants.dart';
import '../logging/app_logger.dart';
import 'api_exception.dart';

/// Maps anything thrown while calling an API into [ApiException].
///
/// A `TypeError` here is a bug in the app's own code, not a bad response:
/// it becomes [UnknownApiException] and is logged as an error, instead of
/// being disguised as the server's fault. Failures while *parsing* a body
/// go through [mapParseError].
ApiException mapError(Object error) {
  if (error is ApiException) return error;
  if (error is DioException) return _mapDio(error);
  if (error is SocketException) return const NoInternetException();
  // Generated `fromJson` (checked mode) throws CheckedFromJsonException; a
  // bad date is a FormatException.
  if (error is CheckedFromJsonException || error is FormatException) {
    return const InvalidResponseException();
  }
  if (error is Error) {
    AppLogger.error('Programming error: ${error.runtimeType}');
  }
  return const UnknownApiException();
}

/// Maps a failure while turning a response body into models. Everything the
/// parser can throw (bad casts, missing fields, bad dates) means the body
/// did not match the contract, so it is always [InvalidResponseException].
ApiException mapParseError(Object error) =>
    error is ApiException ? error : const InvalidResponseException();

ApiException _mapDio(DioException e) {
  // An interceptor may already have produced a typed error.
  final inner = e.error;
  if (inner is ApiException) return inner;

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const TimeoutException();
    case DioExceptionType.connectionError:
      return const NoInternetException();
    case DioExceptionType.badResponse:
      return _mapStatus(e.response);
    case DioExceptionType.badCertificate:
    case DioExceptionType.cancel:
      return const UnknownApiException();
    case DioExceptionType.unknown:
      if (inner is SocketException) return const NoInternetException();
      if (inner is FormatException) return const InvalidResponseException();
      return const UnknownApiException();
  }
}

ApiException _mapStatus(Response<dynamic>? response) {
  final status = response?.statusCode ?? 0;
  final code = _errorCode(response?.data);
  if (code == 'INVALID_CREDENTIALS') return const InvalidCredentialsException();
  if (status >= HttpStatusCode.serverErrorMin) return ServerException(status);
  return switch (status) {
    HttpStatusCode.unauthorized => const UnauthorizedException(),
    HttpStatusCode.forbidden => const ForbiddenException(),
    HttpStatusCode.notFound => const NotFoundException(),
    HttpStatusCode.tooManyRequests => const TooManyRequestsException(),
    HttpStatusCode.badRequest ||
    HttpStatusCode.conflict ||
    HttpStatusCode.unprocessableEntity => BadRequestException(status),
    _ => const UnknownApiException(),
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
