import 'package:meta/meta.dart';

/// Base class for all Swage errors.
///
/// Extend this to create domain-specific error types. All Swage packages
/// use this hierarchy so errors flow consistently through every layer.
@immutable
sealed class SwageError {
  const SwageError({
    required this.message,
    this.code,
    this.cause,
  });

  /// Human-readable description of the error.
  final String message;

  /// Optional machine-readable error code (e.g. 'USER_NOT_FOUND').
  final String? code;

  /// The original exception or error that caused this, if any.
  final Object? cause;

  @override
  String toString() => 'SwageError(code: $code, message: $message)';
}

/// Errors originating from the network or API layer.
final class SwageNetworkError extends SwageError {
  const SwageNetworkError({
    required super.message,
    super.code,
    super.cause,
    this.statusCode,
  });

  /// HTTP status code, if applicable.
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
}

/// Errors from local storage or cache operations.
final class SwageStorageError extends SwageError {
  const SwageStorageError({
    required super.message,
    super.code,
    super.cause,
  });
}

/// Errors from form validation.
final class SwageValidationError extends SwageError {
  const SwageValidationError({
    required super.message,
    super.code,
    this.fieldErrors = const {},
  });

  /// Per-field validation messages, keyed by field name.
  final Map<String, String> fieldErrors;
}

/// Errors from the dependency injection container.
final class SwageDIError extends SwageError {
  const SwageDIError({required super.message, super.code});
}

/// Catch-all for unexpected errors.
final class SwageUnexpectedError extends SwageError {
  const SwageUnexpectedError({
    required super.message,
    super.cause,
  }) : super(code: 'UNEXPECTED');
}

/// Wrap any exception into a [SwageError].
SwageError swageErrorFrom(Object error, [StackTrace? stackTrace]) {
  if (error is SwageError) return error;
  return SwageUnexpectedError(
    message: error.toString(),
    cause: error,
  );
}
