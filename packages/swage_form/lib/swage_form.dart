/// Swage Form — declarative form DSL for the Swage meta-framework.
///
/// Provides:
/// - [SwageFormSchema] — define fields and validators in pure Dart
/// - [SwageFormField] — typed field definitions (text, email, password, etc.)
/// - [SwageValidator] — composable validation rules
/// - [SwageFormController] — manages form state, submission, and errors
/// - [SwageFormBuilder] — widget that renders schema-driven forms
library swage_form;

export 'src/schema/swage_form_schema.dart';
export 'src/schema/swage_form_field.dart';
export 'src/validators/swage_validator.dart';
export 'src/controller/swage_form_controller.dart';
export 'src/widgets/swage_form_builder.dart';
