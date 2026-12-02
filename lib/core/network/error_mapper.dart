import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../constants/app_constants.dart';
import 'api_exception.dart';

/// Maps anything thrown while calling or parsing an API into [ApiException].
ApiException mapError(Object error) {
  if (error is ApiException) return error;
  if (error is DioException) return _mapDio(error);
  if (error is SocketException) return const NoInternetException();
  // Generated `fromJson` (checked mode) throws CheckedFromJsonException; a
  // bad date is a FormatException and any other bad cast a TypeError.
  if (error is CheckedFromJsonException ||
      error is FormatException ||
      error is TypeError) {
    return const InvalidResponseException();
  }
  return const UnknownApiException();
}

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
  if (status == HttpStatusCode.unauthorized) {
    return const UnauthorizedException();
  }
  if (status == HttpStatusCode.notFound) return const NotFoundException();
  if (status >= HttpStatusCode.serverErrorMin) return ServerException(status);
  return const UnknownApiException();
}

/// Reads `{"error": {"code": "..."}}` without trusting the body's shape.
String? _errorCode(Object? body) {
  if (body is Map) {
    final error = body['error'];
    if (error is Map && error['code'] is String) return error['code'] as String;
  }
  return null;
}
