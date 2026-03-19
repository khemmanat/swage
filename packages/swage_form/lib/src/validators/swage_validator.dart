import 'package:meta/meta.dart';

/// A single validation rule applied to a form field.
///
/// Returns null if valid, or a human-readable error string if invalid.
///
/// ```dart
/// final validators = [
///   SwageValidator.required(),
///   SwageValidator.minLength(8),
///   SwageValidator.pattern(r'[A-Z]', message: 'Must contain uppercase'),
/// ];
/// ```
@immutable
class SwageValidator {
  const SwageValidator({
    required this.validate,
    required this.name,
  });

  final String? Function(String value) validate;
  final String name;

  // ── Built-in validators ──────────────────────────────────────────────────

  /// Field must be non-empty.
  factory SwageValidator.required({String message = 'This field is required'}) =>
      SwageValidator(
        name: 'required',
        validate: (v) => v.trim().isEmpty ? message : null,
      );

  /// Minimum character length.
  factory SwageValidator.minLength(int min, {String? message}) =>
      SwageValidator(
        name: 'minLength',
        validate: (v) => v.length < min
            ? message ?? 'Must be at least $min characters'
            : null,
      );

  /// Maximum character length.
  factory SwageValidator.maxLength(int max, {String? message}) =>
      SwageValidator(
        name: 'maxLength',
        validate: (v) =>
            v.length > max ? message ?? 'Must be at most $max characters' : null,
      );

  /// Valid email format.
  factory SwageValidator.email({String message = 'Enter a valid email address'}) =>
      SwageValidator(
        name: 'email',
        validate: (v) {
          final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
          return regex.hasMatch(v) ? null : message;
        },
      );

  /// Valid Thai or international phone number.
  factory SwageValidator.phone({String message = 'Enter a valid phone number'}) =>
      SwageValidator(
        name: 'phone',
        validate: (v) {
          final cleaned = v.replaceAll(RegExp(r'[\s\-\(\)]'), '');
          final regex = RegExp(r'^(\+66|0)[0-9]{8,9}$');
          return regex.hasMatch(cleaned) ? null : message;
        },
      );

  /// Must match a regex pattern.
  factory SwageValidator.pattern(
    String pattern, {
    String message = 'Invalid format',
  }) =>
      SwageValidator(
        name: 'pattern',
        validate: (v) => RegExp(pattern).hasMatch(v) ? null : message,
      );

  /// Must match another field's value (e.g. password confirmation).
  factory SwageValidator.matches(
    String Function() otherValue, {
    String message = 'Values do not match',
  }) =>
      SwageValidator(
        name: 'matches',
        validate: (v) => v == otherValue() ? null : message,
      );

  /// Numeric value must be within range.
  factory SwageValidator.range(
    num min,
    num max, {
    String? message,
  }) =>
      SwageValidator(
        name: 'range',
        validate: (v) {
          final n = num.tryParse(v);
          if (n == null) return 'Must be a number';
          if (n < min || n > max) {
            return message ?? 'Must be between $min and $max';
          }
          return null;
        },
      );

  /// Compose multiple validators — returns the first error found.
  static SwageValidator compose(List<SwageValidator> validators) =>
      SwageValidator(
        name: 'compose',
        validate: (v) {
          for (final validator in validators) {
            final error = validator.validate(v);
            if (error != null) return error;
          }
          return null;
        },
      );
}
