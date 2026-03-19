# swage_core

Foundation layer for the [Swage](https://github.com/khemmanat/swage) Flutter meta-framework.

## Features

- **`SwageResult<T>`** — typed `Result<T, E>` for error handling without exceptions
- **`SwageError`** — structured error hierarchy (network, storage, validation, DI)
- **`SwageDI`** — dependency injection container (GetIt wrapper with ergonomic API)
- **`SwageLogger`** — structured logging with levels, tags, and external sink support
- **`SwageErrorBoundary`** — widget-level error catching with custom fallback UI

## Installation

```yaml
dependencies:
  swage_core: ^0.1.0
```

## Usage

### SwageResult — no more try/catch everywhere

```dart
Future<SwageResult<User>> fetchUser(String id) async {
  try {
    final user = await api.getUser(id);
    return SwageSuccess(user);
  } on Exception catch (e) {
    return SwageFailure(SwageNetworkError(message: e.toString()));
  }
}

final result = await fetchUser('123');
result.when(
  success: (user) => showProfile(user),
  failure: (error) => showError(error.message),
);

// Or use map/flatMapAsync to chain operations
final name = result
  .map((user) => user.name)
  .valueOrNull ?? 'Unknown';
```

### SwageDI — simple dependency injection

```dart
// Register at startup
SwageDI.registerSingleton<ApiClient>(ApiClient(baseUrl: 'https://api.example.com'));
SwageDI.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(SwageDI.get()));

// Resolve anywhere — throws SwageDIError if not registered
final client = SwageDI.get<ApiClient>();

// Safe resolve
final repo = SwageDI.getOrNull<UserRepository>();
```

### SwageLogger — structured logging

```dart
final log = SwageLogger('UserRepository');

log.info('Fetching user', {'id': userId});
log.warning('Cache miss', {'key': cacheKey});
log.error('Fetch failed', error: e, stackTrace: st);

// Pipe to Crashlytics in production
SwageLogger.externalSink = (entry) {
  if (entry.level == SwageLogLevel.error) {
    FirebaseCrashlytics.instance.recordError(entry.error, entry.stackTrace);
  }
};
```

### SwageErrorBoundary — catch widget tree errors

```dart
SwageErrorBoundary(
  fallback: (error) => ErrorScreen(message: error.toString()),
  onError: (error, stack) => crashlytics.recordError(error, stack),
  child: PortfolioScreen(),
)
```

## Error hierarchy

```
SwageError (sealed)
├── SwageNetworkError    statusCode, isUnauthorized, isForbidden, isServerError
├── SwageStorageError    local storage failures
├── SwageValidationError fieldErrors map
├── SwageDIError         dependency injection failures
└── SwageUnexpectedError catch-all wrapper
```

## License

BSD-3-Clause — see [LICENSE](LICENSE)
