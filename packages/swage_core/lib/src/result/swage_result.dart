import 'package:meta/meta.dart';
import 'package:swage_core/swage_core.dart';

/// A typed result that is either a [SwageSuccess] or a [SwageFailure].
///
/// Use this instead of throwing exceptions across layer boundaries.
///
/// ```dart
/// Future<SwageResult<User>> fetchUser(String id) async {
///   try {
///     final user = await api.getUser(id);
///     return SwageSuccess(user);
///   } on SwageNetworkError catch (e) {
///     return SwageFailure(e);
///   }
/// }
///
/// final result = await fetchUser('123');
/// result.when(
///   success: (user) => print(user.name),
///   failure: (error) => print(error.message),
/// );
/// ```
sealed class SwageResult<T> {
  const SwageResult();

  /// Returns true if this result is a [SwageSuccess].
  bool get isSuccess => this is SwageSuccess<T>;

  /// Returns true if this result is a [SwageFailure].
  bool get isFailure => this is SwageFailure<T>;

  /// Returns the value if success, otherwise null.
  T? get valueOrNull => switch (this) {
        SwageSuccess(:final value) => value,
        SwageFailure() => null,
      };

  /// Returns the error if failure, otherwise null.
  SwageError? get errorOrNull => switch (this) {
        SwageSuccess() => null,
        SwageFailure(:final error) => error,
      };

  /// Pattern match on both cases.
  R when<R>({
    required R Function(T value) success,
    required R Function(SwageError error) failure,
  }) =>
      switch (this) {
        SwageSuccess(:final value) => success(value),
        SwageFailure(:final error) => failure(error),
      };

  /// Map the success value to a new type.
  SwageResult<R> map<R>(R Function(T value) transform) => switch (this) {
        SwageSuccess(:final value) => SwageSuccess(transform(value)),
        SwageFailure(:final error) => SwageFailure(error),
      };

  /// Chain async operations that return [SwageResult].
  Future<Object> flatMapAsync<R>(
    Future<SwageResult<R>> Function(T value) transform,
  ) async =>
      switch (this) {
        SwageSuccess(:final value) => transform(value),
        SwageFailure(:final error) => SwageFailure(error),
      };

  /// Execute a side effect on success without transforming.
  SwageResult<T> onSuccess(void Function(T value) action) {
    if (this case SwageSuccess(:final value)) action(value);
    return this;
  }

  /// Execute a side effect on failure without transforming.
  SwageResult<T> onFailure(void Function(SwageError error) action) {
    if (this case SwageFailure(:final error)) action(error);
    return this;
  }
}

/// The success case of [SwageResult].
@immutable
final class SwageSuccess<T> extends SwageResult<T> {
  const SwageSuccess(this.value);
  final T value;

  @override
  String toString() => 'SwageSuccess($value)';
}

/// The failure case of [SwageResult].
@immutable
final class SwageFailure<T> extends SwageResult<T> {
  const SwageFailure(this.error);
  final SwageError error;

  @override
  String toString() => 'SwageFailure(${error.message})';
}

/// Convenience extensions for working with async results.
extension SwageResultFuture<T> on Future<SwageResult<T>> {
  Future<R> when<R>({
    required R Function(T value) success,
    required R Function(SwageError error) failure,
  }) async =>
      (await this).when(success: success, failure: failure);
}
