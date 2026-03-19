/// Swage Network — typed HTTP client for the Swage meta-framework.
///
/// Provides:
/// - [SwageClient] — Dio-based HTTP client with interceptors, retry, token refresh
/// - [SwageNetworkConfig] — base URL, timeout, and auth configuration
/// - [SwageInterceptor] — base class for custom interceptors
/// - [SwageAuthInterceptor] — automatic Bearer token injection + refresh
/// - [SwageRetryInterceptor] — configurable retry with exponential backoff
library swage_network;

export 'src/client/swage_client.dart';
export 'src/client/swage_network_config.dart';
export 'src/interceptors/swage_interceptor.dart';
export 'src/interceptors/swage_retry_interceptor.dart';
export 'src/response/swage_response.dart';
