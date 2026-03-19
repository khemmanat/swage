import 'package:meta/meta.dart';
import '../validators/swage_validator.dart';

/// The type of input for a [SwageFormField].
enum SwageFieldType {
  text,
  email,
  password,
  phone,
  number,
  multiline,
  checkbox,
  select,
  date,
}

/// A single field definition in a [SwageFormSchema].
///
/// ```dart
/// SwageFormField.email(
///   key: 'email',
///   label: 'Email address',
///   validators: [SwageValidator.required(), SwageValidator.email()],
/// )
/// ```
@immutable
class SwageFormField {
  const SwageFormField({
    required this.key,
    required this.type,
    required this.label,
    this.hint,
    this.initialValue,
    this.validators = const [],
    this.asyncValidator,
    this.isRequired = false,
    this.enabled = true,
    this.visibleWhen,
    this.options = const [],
  });

  /// Unique key identifying this field in the form.
  final String key;
  final SwageFieldType type;
  final String label;
  final String? hint;
  final Object? initialValue;
  final List<SwageValidator> validators;

  /// Async validator (e.g. check email uniqueness via API).
  final Future<String?> Function(String value)? asyncValidator;

  final bool isRequired;
  final bool enabled;

  /// Show/hide this field based on other field values.
  final bool Function(Map<String, Object?>)? visibleWhen;

  /// Options for [SwageFieldType.select].
  final List<SwageSelectOption> options;

  // ── Convenience constructors ─────────────────────────────────────────────

  factory SwageFormField.text({
    required String key,
    required String label,
    String? hint,
    String? initialValue,
    List<SwageValidator> validators = const [],
    bool isRequired = false,
  }) =>
      SwageFormField(
        key: key,
        type: SwageFieldType.text,
        label: label,
        hint: hint,
        initialValue: initialValue,
        validators: validators,
        isRequired: isRequired,
      );

  factory SwageFormField.email({
    required String key,
    required String label,
    String? hint,
    List<SwageValidator> validators = const [],
  }) =>
      SwageFormField(
        key: key,
        type: SwageFieldType.email,
        label: label,
        hint: hint,
        validators: [SwageValidator.email(), ...validators],
        isRequired: true,
      );

  factory SwageFormField.password({
    required String key,
    required String label,
    List<SwageValidator> validators = const [],
  }) =>
      SwageFormField(
        key: key,
        type: SwageFieldType.password,
        label: label,
        validators: validators,
        isRequired: true,
      );

  factory SwageFormField.phone({
    required String key,
    required String label,
    String? hint,
    List<SwageValidator> validators = const [],
  }) =>
      SwageFormField(
        key: key,
        type: SwageFieldType.phone,
        label: label,
        hint: hint,
        validators: [SwageValidator.phone(), ...validators],
        isRequired: true,
      );

  factory SwageFormField.select({
    required String key,
    required String label,
    required List<SwageSelectOption> options,
    Object? initialValue,
    List<SwageValidator> validators = const [],
  }) =>
      SwageFormField(
        key: key,
        type: SwageFieldType.select,
        label: label,
        options: options,
        initialValue: initialValue,
        validators: validators,
      );

  SwageFormField copyWith({
    bool? enabled,
    Object? initialValue,
    List<SwageValidator>? validators,
  }) =>
      SwageFormField(
        key: key,
        type: type,
        label: label,
        hint: hint,
        initialValue: initialValue ?? this.initialValue,
        validators: validators ?? this.validators,
        asyncValidator: asyncValidator,
        isRequired: isRequired,
        enabled: enabled ?? this.enabled,
        visibleWhen: visibleWhen,
        options: options,
      );
}

/// An option in a [SwageFieldType.select] field.
@immutable
class SwageSelectOption {
  const SwageSelectOption({required this.value, required this.label});
  final Object value;
  final String label;
}
