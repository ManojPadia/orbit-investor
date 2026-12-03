import 'package:dio/dio.dart';

import '../../../constants/app_constants.dart';
import '../api_endpoints.dart';
import 'mock_backend.dart';
import 'mock_server_config.dart';

/// Answers requests to [ApiEndpoints.baseUrl] from [MockBackend] instead of
/// the network, after a simulated latency.
///
/// Everything above this interceptor (Dio, the auth interceptor, error mapping,
/// JSON parsing, repositories) runs exactly as it would against a real server.
/// To go live, remove this interceptor and change the base URL.
class MockApiInterceptor extends Interceptor {
  MockApiInterceptor({
    required this._backend,
    required this._config,
    required this._isOnline,
  });

  final MockBackend _backend;
  final MockServerConfig Function() _config;

  /// Real device connectivity, so airplane mode behaves like a real network.
  final Future<bool> Function() _isOnline;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final config = _config();

    if (!await _isOnline()) {
      return handler.reject(_connectionError(options));
    }

    await Future<void>.delayed(config.latency);

    if (config.appliesTo(options.path)) {
      switch (config.failure) {
        case SimulatedFailure.none:
          break;
        case SimulatedFailure.noInternet:
          return handler.reject(_connectionError(options));
        case SimulatedFailure.timeout:
          return handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.receiveTimeout,
            ),
          );
        case SimulatedFailure.serverError:
          return _respond(
            options,
            handler,
            MockResponse.error(
              HttpStatusCode.internalServerError,
              'INTERNAL_ERROR',
              'Simulated failure.',
            ),
          );
        case SimulatedFailure.unauthorized:
          return _respond(
            options,
            handler,
            MockResponse.error(
              HttpStatusCode.unauthorized,
              'UNAUTHORIZED',
              'Simulated expiry.',
            ),
          );
      }
    }

    if (config.failTransactionPagesAfterFirst &&
        options.path == ApiEndpoints.transactions &&
        (int.tryParse('${options.queryParameters['page']}') ?? 1) > 1) {
      return _respond(
        options,
        handler,
        MockResponse.error(
          HttpStatusCode.serviceUnavailable,
          'UNAVAILABLE',
          'Simulated page failure.',
        ),
      );
    }

    try {
      final response = await _backend.handle(
        method: options.method,
        path: options.path,
        query: options.queryParameters,
        body: options.data,
        headers: options.headers,
      );
      _respond(options, handler, response);
    } on Object {
      _respond(
        options,
        handler,
        MockResponse.error(
          HttpStatusCode.internalServerError,
          'INTERNAL_ERROR',
          'Mock backend error.',
        ),
      );
    }
  }

  void _respond(
    RequestOptions options,
    RequestInterceptorHandler handler,
    MockResponse mock,
  ) {
    final response = Response<Object>(
      requestOptions: options,
      statusCode: mock.statusCode,
      data: mock.body,
    );
    if (mock.isSuccess) {
      // callFollowingResponseInterceptor: let response interceptors run.
      handler.resolve(response, true);
    } else {
      handler.reject(
        DioException.badResponse(
          statusCode: mock.statusCode,
          requestOptions: options,
          response: response,
        ),
        true,
      );
    }
  }

  DioException _connectionError(RequestOptions options) => DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
}
