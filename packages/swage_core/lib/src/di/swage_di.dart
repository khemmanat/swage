import 'package:get_it/get_it.dart';
import '../result/swage_error.dart';
import '../result/swage_result.dart';

/// Swage's dependency injection container — a thin, ergonomic wrapper over GetIt.
///
/// ```dart
/// // Register at app startup
/// SwageDI.instance
///   ..registerSingleton<ApiClient>(ApiClient())
///   ..registerFactory<UserRepository>(() => UserRepositoryImpl(SwageDI.get()));
///
/// // Resolve anywhere
/// final client = SwageDI.get<ApiClient>();
/// ```
class SwageDI {
  SwageDI._();

  static final GetIt _getIt = GetIt.instance;

  /// Access the underlying GetIt instance for advanced use cases.
  static GetIt get raw => _getIt;

  /// Register a singleton instance.
  static void registerSingleton<T extends Object>(T instance) {
    if (_getIt.isRegistered<T>()) _getIt.unregister<T>();
    _getIt.registerSingleton<T>(instance);
  }

  /// Register a lazy singleton (created on first access).
  static void registerLazySingleton<T extends Object>(T Function() factory) {
    if (_getIt.isRegistered<T>()) _getIt.unregister<T>();
    _getIt.registerLazySingleton<T>(factory);
  }

  /// Register a factory (new instance on each call).
  static void registerFactory<T extends Object>(T Function() factory) {
    if (_getIt.isRegistered<T>()) _getIt.unregister<T>();
    _getIt.registerFactory<T>(factory);
  }

  /// Resolve a registered type. Throws [SwageDIError] if not found.
  static T get<T extends Object>() {
    if (!_getIt.isRegistered<T>()) {
      throw SwageDIError(
        message: 'No registration found for type $T. '
            'Did you forget to call SwageDI.registerSingleton<$T>()?',
        code: 'DI_NOT_REGISTERED',
      );
    }
    return _getIt.get<T>();
  }

  /// Safely resolve a type, returning null if not registered.
  static T? getOrNull<T extends Object>() {
    if (!_getIt.isRegistered<T>()) return null;
    return _getIt.get<T>();
  }

  /// Safely resolve, returning a [SwageResult].
  static SwageResult<T> getResult<T extends Object>() {
    try {
      return SwageSuccess(get<T>());
    } on SwageDIError catch (e) {
      return SwageFailure(e);
    }
  }

  /// Reset all registrations (useful in tests).
  static Future<void> reset() => _getIt.reset();

  /// Check if a type is registered.
  static bool isRegistered<T extends Object>() => _getIt.isRegistered<T>();
}
