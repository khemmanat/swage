import 'package:dio/dio.dart';
import 'package:swage_core/swage_core.dart';
import '../client/swage_network_config.dart';

/// Base class for custom Swage interceptors.
abstract class SwageInterceptor extends Interceptor {}

// ─── Auth Interceptor ────────────────────────────────────────────────────────

/// Automatically injects Bearer tokens and handles 401 token refresh.
class SwageAuthInterceptor extends SwageInterceptor {
  SwageAuthInterceptor(this._config, this._dio);

  final SwageAuthConfig _config;
  final Dio _dio;
  final _log = SwageLogger('SwageAuthInterceptor');
  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _config.tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers[_config.headerName] =
          '${_config.tokenPrefix} $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !_isRefreshing &&
        _config.refreshTokenProvider != null) {
      _isRefreshing = true;
      try {
        final newToken = await _config.refreshTokenProvider!();
        if (newToken != null) {
          _log.info('Token refreshed, retrying request');
          final opts = err.requestOptions;
          opts.headers[_config.headerName] =
              '${_config.tokenPrefix} $newToken';
          final response = await _dio.fetch(opts);
          handler.resolve(response);
          return;
        }
      } catch (e) {
        _log.warning('Token refresh failed', {'error': e.toString()});
        await _config.onRefreshFailed?.call();
      } finally {
        _isRefreshing = false;
      }
    }
    handler.next(err);
  }
}
