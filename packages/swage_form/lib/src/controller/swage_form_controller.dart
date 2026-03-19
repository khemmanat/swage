import 'package:flutter/foundation.dart';
import 'package:swage_core/swage_core.dart';
import '../schema/swage_form_schema.dart';

/// The state of a [SwageFormController].
enum SwageFormStatus { idle, validating, submitting, success, error }

/// Manages all state for a [SwageFormSchema] — values, errors, submission.
///
/// Integrates with any state manager via [ChangeNotifier].
///
/// ```dart
/// final controller = SwageFormController(schema: loginSchema);
///
/// // With Riverpod:
/// final formProvider = ChangeNotifierProvider(
///   (ref) => SwageFormController(schema: loginSchema),
/// );
/// ```
class SwageFormController extends ChangeNotifier {
  SwageFormController({required this.schema}) {
    _initValues();
  }

  final SwageFormSchema schema;
  final _log = SwageLogger('SwageFormController');

  final Map<String, Object?> _values = {};
  final Map<String, String?> _errors = {};
  final Map<String, bool> _touched = {};
  final Map<String, bool> _asyncValidating = {};

  SwageFormStatus _status = SwageFormStatus.idle;
  String? _submitError;
  int _currentStep = 0;

  // ── Getters ──────────────────────────────────────────────────────────────

  Map<String, Object?> get values => Map.unmodifiable(_values);
  Map<String, String?> get errors => Map.unmodifiable(_errors);
  SwageFormStatus get status => _status;
  String? get submitError => _submitError;
  int get currentStep => _currentStep;
  bool get isSubmitting => _status == SwageFormStatus.submitting;
  bool get isSuccess => _status == SwageFormStatus.success;

  Object? getValue(String key) => _values[key];
  String? getError(String key) => _errors[key];
  bool isTouched(String key) => _touched[key] ?? false;
  bool isAsyncValidating(String key) => _asyncValidating[key] ?? false;

  bool get isValid => _errors.values.every((e) => e == null);

  bool get isCurrentStepValid {
    final stepFields = schema.fieldsForStep(_currentStep);
    return stepFields.every((f) => _errors[f.key] == null);
  }

  // ── Mutations ────────────────────────────────────────────────────────────

  void _initValues() {
    for (final field in schema.fields) {
      _values[field.key] = field.initialValue;
      _errors[field.key] = null;
      _touched[field.key] = false;
    }
  }

  /// Update a field value and optionally validate.
  void setValue(String key, Object? value) {
    _values[key] = value;
    if (schema.validateOnChange && (_touched[key] ?? false)) {
      _validateField(key, value?.toString() ?? '');
    }
    notifyListeners();
  }

  /// Mark a field as touched (user has focused + left the field).
  void touchField(String key) {
    _touched[key] = true;
    if (schema.validateOnBlur) {
      _validateField(key, _values[key]?.toString() ?? '');
    }
    notifyListeners();
  }

  void _validateField(String key, String value) {
    final field = schema.fields.firstWhere((f) => f.key == key);
    String? error;
    for (final validator in field.validators) {
      error = validator.validate(value);
      if (error != null) break;
    }
    _errors[key] = error;
  }

  bool _validateAll() {
    var valid = true;
    for (final field in schema.fields) {
      _touched[field.key] = true;
      _validateField(field.key, _values[field.key]?.toString() ?? '');
      if (_errors[field.key] != null) valid = false;
    }
    notifyListeners();
    return valid;
  }

  // ── Multi-step navigation ────────────────────────────────────────────────

  /// Advance to next step if current step is valid.
  bool nextStep() {
    final stepFields = schema.fieldsForStep(_currentStep);
    for (final field in stepFields) {
      _touched[field.key] = true;
      _validateField(field.key, _values[field.key]?.toString() ?? '');
    }
    notifyListeners();
    if (!isCurrentStepValid) return false;
    if (_currentStep < schema.totalSteps - 1) {
      _currentStep++;
      notifyListeners();
      return true;
    }
    return false;
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // ── Submission ───────────────────────────────────────────────────────────

  /// Validate all fields and submit if valid.
  Future<bool> submit() async {
    if (!_validateAll()) {
      _log.warning('Form ${schema.id} submitted with validation errors');
      return false;
    }

    _status = SwageFormStatus.submitting;
    _submitError = null;
    notifyListeners();

    try {
      final error = await schema.onSubmit(_values);
      if (error != null) {
        _status = SwageFormStatus.error;
        _submitError = error;
        _log.warning('Form ${schema.id} submit returned error', {'error': error});
        notifyListeners();
        return false;
      }
      _status = SwageFormStatus.success;
      _log.info('Form ${schema.id} submitted successfully');
      notifyListeners();
      return true;
    } catch (e, st) {
      _status = SwageFormStatus.error;
      _submitError = 'An unexpected error occurred';
      _log.error('Form ${schema.id} submit threw', error: e, stackTrace: st);
      notifyListeners();
      return false;
    }
  }

  /// Reset all values, errors, and status to initial state.
  void reset() {
    _initValues();
    _touched.clear();
    _asyncValidating.clear();
    _status = SwageFormStatus.idle;
    _submitError = null;
    _currentStep = 0;
    notifyListeners();
  }
}
