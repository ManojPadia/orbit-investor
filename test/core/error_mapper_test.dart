import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:orbit_investor/core/network/api_exception.dart';
import 'package:orbit_investor/core/network/error_mapper.dart';

DioException _status(int code, [Object? body]) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: code,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: code, data: body),
  );
}

DioException _type(DioExceptionType type) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: type,
);

void main() {
  test('timeouts map to TimeoutException', () {
    for (final t in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      expect(mapError(_type(t)), isA<TimeoutException>());
    }
  });

  test('connection errors map to NoInternetException', () {
    expect(
      mapError(_type(DioExceptionType.connectionError)),
      isA<NoInternetException>(),
    );
  });

  test('HTTP statuses map to typed errors', () {
    expect(mapError(_status(500)), isA<ServerException>());
    expect(mapError(_status(503)), isA<ServerException>());
    expect(mapError(_status(404)), isA<NotFoundException>());
    expect(mapError(_status(401)), isA<UnauthorizedException>());
    expect(mapError(_status(418)), isA<UnknownApiException>());
  });

  test('INVALID_CREDENTIALS error code wins over the 401 status', () {
    final e = _status(401, {
      'error': {'code': 'INVALID_CREDENTIALS', 'message': 'x'},
    });
    expect(mapError(e), isA<InvalidCredentialsException>());
    expect(mapError(e).userMessage, 'Invalid username or password');
  });

  test('parsing failures map to InvalidResponseException', () {
    expect(
      mapError(const FormatException('bad')),
      isA<InvalidResponseException>(),
    );
    expect(
      mapError(CheckedFromJsonException({}, 'amount', 'Model', null)),
      isA<InvalidResponseException>(),
    );
  });

  test('user messages never contain raw exception text', () {
    final e = mapError(Exception('SocketException: secret stack trace'));
    expect(e.userMessage, isNot(contains('SocketException')));
  });
}
