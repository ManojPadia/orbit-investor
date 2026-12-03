import 'package:dio/dio.dart';

import '../logging/app_logger.dart';
import 'api_exception.dart';
import 'error_mapper.dart';

/// Thin wrapper over [Dio] used by every repository.
///
/// It performs the request, hands the decoded body to a parser that builds
/// model objects, and converts *any* failure (network, HTTP status, malformed
/// JSON, missing fields) into a typed `ApiException`. Repositories therefore
/// never see Dio types and never leak raw exception text to the UI.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Object? body) parse,
  }) =>
      _send(
        path,
        () => _dio.get<Object>(path, queryParameters: query),
        parse,
      );

  Future<T> post<T>(
    String path, {
    Object? data,
    required T Function(Object? body) parse,
  }) =>
      _send(path, () => _dio.post<Object>(path, data: data), parse);

  Future<T> _send<T>(
    String path,
    Future<Response<Object>> Function() request,
    T Function(Object? body) parse,
  ) async {
    final Response<Object> response;
    try {
      response = await request();
    } on Object catch (error) {
      throw _logged(path, mapError(error));
    }
    // Parsed separately: a failure here is always a bad body.
    try {
      return parse(response.data);
    } on Object catch (error) {
      throw _logged(path, mapParseError(error));
    }
  }

  /// Only the resource and the error *type* are logged - never bodies,
  /// amounts, credentials, or the ids inside the path.
  static ApiException _logged(String path, ApiException error) {
    AppLogger.warn('Request failed: ${_resource(path)} -> ${error.runtimeType}');
    return error;
  }

  /// `/transactions/TXN26111801` → `transactions`: the endpoint, no ids.
  static String _resource(String path) =>
      Uri.parse(path).pathSegments.firstOrNull ?? '';
}
