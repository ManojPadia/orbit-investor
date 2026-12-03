import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:orbit_investor/core/data/network/mock/mock_backend.dart';

import 'test_overrides.dart';

/// A Dio transport whose every reply comes from [handler]. Tests swap the
/// handler to turn the "network" from healthy to failing mid-test.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this.handler);

  Future<ResponseBody> Function(RequestOptions request) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

/// A Dio over [adapter], with the app's JSON settings.
Dio scriptedDio(ScriptedAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://test', responseType: ResponseType.json))
      ..httpClientAdapter = adapter;

ResponseBody jsonReply(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody textReply(int status, String body) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['text/html'],
  },
);

/// Real responses from the mock backend over the real asset files, as a
/// signed-in client would get them.
Future<ResponseBody> Function(RequestOptions) mockBackendReplies() {
  final backend = MockBackend(
    loadAsset: (file) async => File('assets/mock/$file').readAsStringSync(),
  );
  final token = demoSession().token;
  return (request) async {
    final reply = await backend.handle(
      method: request.method,
      path: request.path,
      query: request.queryParameters,
      body: request.data,
      headers: {'Authorization': 'Bearer $token'},
    );
    return jsonReply(reply.statusCode, reply.body);
  };
}

/// What can go wrong on the wire, each as Dio would report it.
enum WireFailure {
  offline,
  timeout,
  serverError,
  serviceUnavailable,
  notFound,
  unauthorized,
  wrongShape,
  notJson;

  Future<ResponseBody> reply(RequestOptions request) async => switch (this) {
    offline => throw DioException.connectionError(
      requestOptions: request,
      reason: 'offline',
    ),
    timeout => throw DioException.receiveTimeout(
      timeout: const Duration(seconds: 15),
      requestOptions: request,
    ),
    serverError => jsonReply(500, _error('INTERNAL_ERROR')),
    serviceUnavailable => jsonReply(503, _error('UNAVAILABLE')),
    notFound => jsonReply(404, _error('NOT_FOUND')),
    unauthorized => jsonReply(401, _error('UNAUTHORIZED')),
    // Valid JSON, but an array where an object is expected.
    wrongShape => jsonReply(200, const [1, 2, 3]),
    // A captive portal or proxy page instead of the API.
    notJson => textReply(200, '<html>Sign in to Wi-Fi</html>'),
  };

  static Map<String, Object> _error(String code) => {
    'error': {'code': code, 'message': 'x'},
  };
}
