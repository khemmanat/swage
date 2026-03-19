import 'package:flutter_test/flutter_test.dart';
import 'package:swage_core/swage_core.dart';

void main() {
  group('SwageResult', () {
    test('SwageSuccess returns value', () {
      const result = SwageSuccess(42);
      expect(result.isSuccess, true);
      expect(result.isFailure, false);
      expect(result.valueOrNull, 42);
      expect(result.errorOrNull, null);
    });

    test('SwageFailure returns error', () {
      const error = SwageUnexpectedError(message: 'oops');
      const result = SwageFailure<int>(error);
      expect(result.isSuccess, false);
      expect(result.isFailure, true);
      expect(result.valueOrNull, null);
      expect(result.errorOrNull, error);
    });

    test('when() dispatches correctly', () {
      const SwageResult<int> success = SwageSuccess(1);
      final out = success.when(
        success: (v) => 'got $v',
        failure: (e) => 'error',
      );
      expect(out, 'got 1');

      const SwageResult<int> failure =
          SwageFailure(SwageUnexpectedError(message: 'bad'));
      final out2 = failure.when(
        success: (v) => 'got $v',
        failure: (e) => 'error: ${e.message}',
      );
      expect(out2, 'error: bad');
    });

    test('map() transforms success value', () {
      const result = SwageSuccess(5);
      final mapped = result.map((v) => v * 2);
      expect(mapped.valueOrNull, 10);
    });

    test('map() passes failure through', () {
      const error = SwageNetworkError(message: 'timeout', statusCode: 408);
      const result = SwageFailure<int>(error);
      final mapped = result.map((v) => v * 2);
      expect(mapped.isFailure, true);
      expect(mapped.errorOrNull, error);
    });

    test('onSuccess() fires side effect on success', () {
      var called = false;
      const SwageResult<int> result = SwageSuccess(1);
      result.onSuccess((_) => called = true);
      expect(called, true);
    });

    test('onFailure() fires side effect on failure', () {
      var called = false;
      const SwageResult<int> result =
          SwageFailure(SwageUnexpectedError(message: 'x'));
      result.onFailure((_) => called = true);
      expect(called, true);
    });
  });

  group('SwageError', () {
    test('SwageNetworkError exposes status helpers', () {
      const e = SwageNetworkError(message: 'Unauthorized', statusCode: 401);
      expect(e.isUnauthorized, true);
      expect(e.isForbidden, false);
      expect(e.isServerError, false);
    });

    test('swageErrorFrom wraps unknown exceptions', () {
      final e = swageErrorFrom(Exception('boom'));
      expect(e, isA<SwageUnexpectedError>());
    });

    test('swageErrorFrom passes through existing SwageError', () {
      const original = SwageStorageError(message: 'disk full');
      expect(swageErrorFrom(original), same(original));
    });
  });

  group('SwageDI', () {
    setUp(() async => SwageDI.reset());

    test('registers and resolves a singleton', () {
      SwageDI.registerSingleton<String>('hello');
      expect(SwageDI.get<String>(), 'hello');
    });

    test('throws SwageDIError when type not registered', () {
      expect(() => SwageDI.get<double>(), throwsA(isA<SwageDIError>()));
    });

    test('getOrNull returns null when not registered', () {
      expect(SwageDI.getOrNull<double>(), null);
    });

    test('getResult returns failure when not registered', () {
      final result = SwageDI.getResult<double>();
      expect(result.isFailure, true);
    });

    test('registerFactory creates new instance each call', () {
      var count = 0;
      SwageDI.registerFactory<int>(() => ++count);
      SwageDI.get<int>();
      SwageDI.get<int>();
      expect(count, 2);
    });
  });
}
