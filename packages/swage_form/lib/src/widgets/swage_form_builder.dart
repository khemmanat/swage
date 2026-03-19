import 'package:flutter/material.dart';
import '../controller/swage_form_controller.dart';
import '../schema/swage_form_field.dart';

/// Renders a [SwageFormController]'s schema as Flutter widgets automatically.
///
/// ```dart
/// SwageFormBuilder(
///   controller: controller,
///   builder: (context, fields, submit) => Column(
///     children: [
///       ...fields,
///       ElevatedButton(onPressed: submit, child: Text('Login')),
///     ],
///   ),
/// )
/// ```
class SwageFormBuilder extends StatelessWidget {
  const SwageFormBuilder({
    super.key,
    required this.controller,
    required this.builder,
  });

  final SwageFormController controller;

  /// Called with the auto-rendered field widgets and a submit callback.
  final Widget Function(
    BuildContext context,
    List<Widget> fields,
    Future<void> Function() submit,
  ) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final currentFields = controller.schema.fieldsForStep(
          controller.currentStep,
        );
        final visibleFields = currentFields
            .where((f) => f.visibleWhen?.call(controller.values) ?? true)
            .toList();

        final fieldWidgets = visibleFields.map((field) {
          return _SwageFieldWidget(
            key: ValueKey(field.key),
            field: field,
            controller: controller,
          );
        }).toList();

        return builder(
          context,
          fieldWidgets,
          () async => controller.submit(),
        );
      },
    );
  }
}

class _SwageFieldWidget extends StatefulWidget {
  const _SwageFieldWidget({
    super.key,
    required this.field,
    required this.controller,
  });

  final SwageFormField field;
  final SwageFormController controller;

  @override
  State<_SwageFieldWidget> createState() => _SwageFieldWidgetState();
}

class _SwageFieldWidgetState extends State<_SwageFieldWidget> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    final initial = widget.controller.getValue(widget.field.key);
    _textController = TextEditingController(
      text: initial?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final ctrl = widget.controller;
    final error = ctrl.getError(field.key);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: switch (field.type) {
        SwageFieldType.select => _buildSelect(field, ctrl, error),
        SwageFieldType.checkbox => _buildCheckbox(field, ctrl),
        _ => _buildTextField(field, ctrl, error),
      },
    );
  }

  Widget _buildTextField(
    SwageFormField field,
    SwageFormController ctrl,
    String? error,
  ) {
    return TextFormField(
      controller: _textController,
      enabled: field.enabled,
      obscureText: field.type == SwageFieldType.password,
      keyboardType: switch (field.type) {
        SwageFieldType.email => TextInputType.emailAddress,
        SwageFieldType.phone => TextInputType.phone,
        SwageFieldType.number => TextInputType.number,
        SwageFieldType.multiline => TextInputType.multiline,
        _ => TextInputType.text,
      },
      maxLines: field.type == SwageFieldType.multiline ? null : 1,
      decoration: InputDecoration(
        labelText: field.label +
            (field.isRequired ? ' *' : ''),
        hintText: field.hint,
        errorText: error,
        border: const OutlineInputBorder(),
      ),
      onChanged: (v) => ctrl.setValue(field.key, v),
      onEditingComplete: () => ctrl.touchField(field.key),
    );
  }

  Widget _buildSelect(
    SwageFormField field,
    SwageFormController ctrl,
    String? error,
  ) {
    final value = ctrl.getValue(field.key);
    return DropdownButtonFormField<Object>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: field.label,
        errorText: error,
        border: const OutlineInputBorder(),
      ),
      items: field.options
          .map((o) => DropdownMenuItem(value: o.value, child: Text(o.label)))
          .toList(),
      onChanged: field.enabled ? (v) => ctrl.setValue(field.key, v) : null,
    );
  }

  Widget _buildCheckbox(SwageFormField field, SwageFormController ctrl) {
    final value = ctrl.getValue(field.key) as bool? ?? false;
    return CheckboxListTile(
      title: Text(field.label),
      value: value,
      enabled: field.enabled,
      onChanged: (v) => ctrl.setValue(field.key, v),
      contentPadding: EdgeInsets.zero,
    );
  }
}
