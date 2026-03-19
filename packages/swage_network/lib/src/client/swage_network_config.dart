import 'package:meta/meta.dart';

/// Configuration for [SwageClient].
///
/// ```dart
/// final config = SwageNetworkConfig(
///   baseUrl: 'https://api.aomwise.com',
///   connectTimeout: Duration(seconds: 10),
///   auth: SwageAuthConfig(
///     tokenProvider: () async => secureStorage.read('access_token'),
///     refreshToken: (refreshToken) async => authRepo.refresh(refreshToken),
///   ),
/// );
/// ```
@immutable
class SwageNetworkConfig {
  const SwageNetworkConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 30),
    this.defaultHeaders = const {},
    this.auth,
    this.retry = const SwageRetryConfig(),
    this.enableLogging = true,
  });

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Map<String, String> defaultHeaders;
  final SwageAuthConfig? auth;
  final SwageRetryConfig retry;
  final bool enableLogging;
}

/// Authentication configuration for [SwageNetworkConfig].
@immutable
class SwageAuthConfig {
  const SwageAuthConfig({
    required this.tokenProvider,
    this.refreshTokenProvider,
    this.onRefreshFailed,
    this.headerName = 'Authorization',
    this.tokenPrefix = 'Bearer',
  });

  /// Returns the current access token.
  final Future<String?> Function() tokenProvider;

  /// Called when 401 is received — returns new access token or null.
  final Future<String?> Function()? refreshTokenProvider;

  /// Called when token refresh fails (e.g. force logout).
  final Future<void> Function()? onRefreshFailed;

  final String headerName;
  final String tokenPrefix;
}

/// Retry configuration for [SwageNetworkConfig].
@immutable
class SwageRetryConfig {
  const SwageRetryConfig({
    this.maxAttempts = 3,
    this.retryOn = const {408, 429, 500, 502, 503, 504},
    this.initialDelay = const Duration(milliseconds: 500),
    this.backoffMultiplier = 2.0,
  });

  final int maxAttempts;
  final Set<int> retryOn;
  final Duration initialDelay;
  final double backoffMultiplier;
}
