import 'package:dio/dio.dart';
import 'package:swage_core/swage_core.dart';

import 'swage_network_config.dart';
import '../interceptors/swage_auth_interceptor.dart';
import '../interceptors/swage_retry_interceptor.dart';

/// The main HTTP client for Swage applications.
///
/// Wraps Dio with typed results, automatic auth, retry, and structured logging.
///
/// ```dart
/// // Register once at startup
/// final client = SwageClient(SwageNetworkConfig(
///   baseUrl: 'https://api.aomwise.com',
///   auth: SwageAuthConfig(tokenProvider: () => storage.read('token')),
/// ));
/// SwageDI.registerSingleton<SwageClient>(client);
///
/// // Use in repositories
/// final result = await client.get<Map<String, dynamic>>('/users/me');
/// result.when(
///   success: (data) => User.fromJson(data),
///   failure: (error) => handleError(error),
/// );
/// ```
class SwageClient {
  SwageClient(this.config) {
    _dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...config.defaultHeaders,
        },
      ),
    );

    if (config.auth != null) {
      _dio.interceptors.add(SwageAuthInterceptor(config.auth!, _dio));
    }

    _dio.interceptors.add(SwageRetryInterceptor(config.retry, _dio));

    if (config.enableLogging) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => _log.debug(obj.toString()),
      ));
    }
  }

  final SwageNetworkConfig config;
  late final Dio _dio;
  final _log = SwageLogger('SwageClient');

  /// Access the underlying Dio instance for advanced use cases.
  Dio get raw => _dio;

  /// GET request returning [SwageResult].
  Future<SwageResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? fromJson,
  }) =>
      _request('GET', path,
          queryParameters: queryParameters, fromJson: fromJson);

  /// POST request returning [SwageResult].
  Future<SwageResult<T>> post<T>(
    String path, {
    dynamic data,
    T Function(dynamic data)? fromJson,
  }) =>
      _request('POST', path, data: data, fromJson: fromJson);

  /// PUT request returning [SwageResult].
  Future<SwageResult<T>> put<T>(
    String path, {
    dynamic data,
    T Function(dynamic data)? fromJson,
  }) =>
      _request('PUT', path, data: data, fromJson: fromJson);

  /// PATCH request returning [SwageResult].
  Future<SwageResult<T>> patch<T>(
    String path, {
    dynamic data,
    T Function(dynamic data)? fromJson,
  }) =>
      _request('PATCH', path, data: data, fromJson: fromJson);

  /// DELETE request returning [SwageResult].
  Future<SwageResult<T>> delete<T>(
    String path, {
    T Function(dynamic data)? fromJson,
  }) =>
      _request('DELETE', path, fromJson: fromJson);

  Future<SwageResult<T>> _request<T>(
    String method,
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? fromJson,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(method: method),
      );

      final body = response.data;
      final parsed = fromJson != null ? fromJson(body) : body as T;
      return SwageSuccess(parsed);
    } on DioException catch (e) {
      return SwageFailure(_dioErrorToSwage(e));
    } catch (e) {
      return SwageFailure(swageErrorFrom(e));
    }
  }

  SwageNetworkError _dioErrorToSwage(DioException e) {
    final statusCode = e.response?.statusCode;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out',
      DioExceptionType.receiveTimeout => 'Response timed out',
      DioExceptionType.badResponse =>
        'Server error ${statusCode}: ${e.response?.statusMessage}',
      DioExceptionType.cancel => 'Request cancelled',
      _ => e.message ?? 'Network error',
    };

    return SwageNetworkError(
      message: message,
      statusCode: statusCode,
      code: 'HTTP_$statusCode',
      cause: e,
    );
  }
}
