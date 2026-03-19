# swage_network

Typed HTTP client for the [Swage](https://github.com/khemmanat/swage) Flutter meta-framework. Built on Dio with automatic token refresh, retry, and `SwageResult` responses.

## Features

- **`SwageClient`** — typed HTTP client returning `SwageResult<T>` (no exceptions)
- **`SwageAuthInterceptor`** — automatic Bearer token injection + 401 refresh
- **`SwageRetryInterceptor`** — exponential backoff on configurable status codes
- **`SwageResponse<T>`** — standard API envelope unwrapper with pagination meta
- **`SwageNetworkConfig`** — typed configuration (base URL, timeouts, auth, retry)

## Installation

```yaml
dependencies:
  swage_core: ^0.1.0
  swage_network: ^0.1.0
```

## Usage

### Setup

```dart
final client = SwageClient(
  SwageNetworkConfig(
    baseUrl: 'https://api.aomwise.com',
    connectTimeout: Duration(seconds: 10),
    auth: SwageAuthConfig(
      tokenProvider: () => vault.readSecure('access_token'),
      refreshTokenProvider: () => authRepo.refreshToken(),
      onRefreshFailed: () => navigateToLogin(),
    ),
    retry: SwageRetryConfig(
      maxAttempts: 3,
      retryOn: {408, 429, 500, 503},
    ),
  ),
);

SwageDI.registerSingleton<SwageClient>(client);
```

### Making requests

```dart
// GET — typed with fromJson
final result = await client.get<User>(
  '/users/me',
  fromJson: (data) => User.fromJson(data),
);

// POST with body
final result = await client.post<Order>(
  '/orders',
  data: order.toJson(),
  fromJson: (data) => Order.fromJson(data),
);

// Handle result
result.when(
  success: (user) => setState(() => _user = user),
  failure: (error) {
    if (error is SwageNetworkError && error.isUnauthorized) {
      navigateToLogin();
    } else {
      showSnackbar(error.message);
    }
  },
);
```

### Standard envelope unwrapping

```dart
// For APIs that return { data: {...}, message: "ok", meta: { total, page, per_page } }
final result = await client.get<SwageResponse<List<Product>>>(
  '/products',
  fromJson: (data) => SwageResponse.fromJson(
    data,
    (json) => (json as List).map((e) => Product.fromJson(e)).toList(),
  ),
);

result.onSuccess((response) {
  final products = response.data;
  final hasMore = response.meta?.hasNextPage ?? false;
});
```

## License

BSD-3-Clause — see [LICENSE](LICENSE)
