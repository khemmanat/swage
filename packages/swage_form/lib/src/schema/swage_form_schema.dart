import 'package:meta/meta.dart';
import 'swage_form_field.dart';

/// Defines the structure of a form: its fields, steps, and submit handler.
///
/// ```dart
/// final loginSchema = SwageFormSchema(
///   id: 'login',
///   fields: [
///     SwageFormField.email(key: 'email', label: 'Email'),
///     SwageFormField.password(key: 'password', label: 'Password'),
///   ],
///   onSubmit: (values) async {
///     final result = await authRepo.login(
///       email: values['email'] as String,
///       password: values['password'] as String,
///     );
///     return result;
///   },
/// );
/// ```
@immutable
class SwageFormSchema {
  const SwageFormSchema({
    required this.id,
    required this.fields,
    required this.onSubmit,
    this.steps,
    this.submitLabel = 'Submit',
    this.validateOnChange = true,
    this.validateOnBlur = true,
  });

  /// Unique identifier for this form — used for state keying.
  final String id;

  /// All fields defined for this form.
  final List<SwageFormField> fields;

  /// Multi-step configuration — if null, the form is single-step.
  final List<SwageFormStep>? steps;

  /// Called when all validation passes and the user submits.
  /// Return null for success, or a string error message for failure.
  final Future<String?> Function(Map<String, Object?> values) onSubmit;

  final String submitLabel;
  final bool validateOnChange;
  final bool validateOnBlur;

  bool get isMultiStep => steps != null && steps!.isNotEmpty;
  int get totalSteps => steps?.length ?? 1;

  /// Get fields belonging to a specific step.
  List<SwageFormField> fieldsForStep(int stepIndex) {
    if (!isMultiStep) return fields;
    final step = steps![stepIndex];
    return fields.where((f) => step.fieldKeys.contains(f.key)).toList();
  }
}

/// A single step in a multi-step [SwageFormSchema].
@immutable
class SwageFormStep {
  const SwageFormStep({
    required this.title,
    required this.fieldKeys,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  /// Keys of fields that belong to this step.
  final List<String> fieldKeys;
}
