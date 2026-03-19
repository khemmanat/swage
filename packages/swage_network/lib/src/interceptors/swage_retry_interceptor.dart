import 'package:dio/dio.dart';
import 'package:swage_core/swage_core.dart';
import '../client/swage_network_config.dart';

/// Retries failed requests with exponential backoff.
class SwageRetryInterceptor extends Interceptor {
  SwageRetryInterceptor(this._config, this._dio);

  final SwageRetryConfig _config;
  final Dio _dio;
  final _log = SwageLogger('SwageRetryInterceptor');

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final attempt = err.requestOptions.extra['_swage_attempt'] as int? ?? 0;
    final shouldRetry = statusCode != null &&
        _config.retryOn.contains(statusCode) &&
        attempt < _config.maxAttempts - 1;

    if (!shouldRetry) {
      handler.next(err);
      return;
    }

    final delay = _config.initialDelay *
        (_config.backoffMultiplier * attempt).clamp(1, 32).toInt();

    _log.warning(
      'Request failed with $statusCode, retrying in ${delay.inMilliseconds}ms',
      {'attempt': attempt + 1, 'maxAttempts': _config.maxAttempts},
    );

    await Future.delayed(delay);

    try {
      final opts = err.requestOptions;
      opts.extra['_swage_attempt'] = attempt + 1;
      final response = await _dio.fetch(opts);
      handler.resolve(response);
    } catch (e) {
      handler.next(err);
    }
  }
}
