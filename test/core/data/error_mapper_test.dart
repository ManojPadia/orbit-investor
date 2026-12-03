import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:orbit_investor/core/data/error_mapper.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/presentation/failure_messages.dart';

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
  test('timeouts map to TimeoutFailure', () {
    for (final t in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      expect(mapError(_type(t)), isA<TimeoutFailure>());
    }
  });

  test('connection errors map to NoInternetFailure', () {
    expect(
      mapError(_type(DioExceptionType.connectionError)),
      isA<NoInternetFailure>(),
    );
  });

  test('HTTP statuses map to typed errors', () {
    expect(mapError(_status(500)), isA<ServerFailure>());
    expect(mapError(_status(503)), isA<ServerFailure>());
    expect(mapError(_status(404)), isA<NotFoundFailure>());
    expect(mapError(_status(401)), isA<UnauthorizedFailure>());
    expect(mapError(_status(418)), isA<UnknownFailure>());
  });

  test('client errors get their own types, not "Unknown"', () {
    for (final code in [400, 409, 422]) {
      expect(
        mapError(_status(code)),
        isA<BadRequestFailure>().having((e) => e.statusCode, 'status', code),
      );
    }
    expect(mapError(_status(403)), isA<ForbiddenFailure>());
    expect(mapError(_status(429)), isA<TooManyRequestsFailure>());
  });

  test('a TypeError outside parsing is our bug, not a bad response', () {
    Object? typeError;
    try {
      (Object() as dynamic) as int;
    } on TypeError catch (e) {
      typeError = e;
    }
    expect(mapError(typeError!), isA<UnknownFailure>());
  });

  test('anything thrown while parsing a body is an invalid response', () {
    expect(mapParseError(StateError('x')), isA<InvalidResponseFailure>());
    expect(mapParseError(const FormatException('x')), isA<InvalidResponseFailure>());
    expect(mapParseError(const NotFoundFailure()), isA<NotFoundFailure>());
  });

  test('INVALID_CREDENTIALS error code wins over the 401 status', () {
    final e = _status(401, {
      'error': {'code': 'INVALID_CREDENTIALS', 'message': 'x'},
    });
    expect(mapError(e), isA<InvalidCredentialsFailure>());
    expect(mapError(e).userMessage, 'Invalid username or password');
  });

  test('parsing failures map to InvalidResponseFailure', () {
    expect(
      mapError(const FormatException('bad')),
      isA<InvalidResponseFailure>(),
    );
    expect(
      mapError(CheckedFromJsonException({}, 'amount', 'Model', null)),
      isA<InvalidResponseFailure>(),
    );
  });

  test('user messages never contain raw exception text', () {
    final e = mapError(Exception('SocketException: secret stack trace'));
    expect(e.userMessage, isNot(contains('SocketException')));
  });
}
