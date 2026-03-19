import 'package:flutter_test/flutter_test.dart';
import 'package:swage_form/swage_form.dart';

void main() {
  group('SwageValidator', () {
    test('required rejects empty string', () {
      final v = SwageValidator.required();
      expect(v.validate(''), isNotNull);
      expect(v.validate('  '), isNotNull);
      expect(v.validate('hello'), isNull);
    });

    test('email accepts valid addresses', () {
      final v = SwageValidator.email();
      expect(v.validate('user@example.com'), isNull);
      expect(v.validate('not-an-email'), isNotNull);
      expect(v.validate('missing@tld'), isNotNull);
    });

    test('minLength enforces minimum', () {
      final v = SwageValidator.minLength(8);
      expect(v.validate('short'), isNotNull);
      expect(v.validate('longenough'), isNull);
    });

    test('maxLength enforces maximum', () {
      final v = SwageValidator.maxLength(5);
      expect(v.validate('hi'), isNull);
      expect(v.validate('toolongstring'), isNotNull);
    });

    test('phone accepts Thai mobile numbers', () {
      final v = SwageValidator.phone();
      expect(v.validate('0812345678'), isNull);
      expect(v.validate('+66812345678'), isNull);
      expect(v.validate('123'), isNotNull);
    });

    test('matches validates against another field value', () {
      String password = 'secret123';
      final v = SwageValidator.matches(() => password);
      expect(v.validate('secret123'), isNull);
      expect(v.validate('wrongpass'), isNotNull);
      password = 'changed';
      expect(v.validate('changed'), isNull);
    });

    test('range validates numeric bounds', () {
      final v = SwageValidator.range(1, 100);
      expect(v.validate('50'), isNull);
      expect(v.validate('0'), isNotNull);
      expect(v.validate('101'), isNotNull);
      expect(v.validate('notanumber'), isNotNull);
    });

    test('compose returns first error only', () {
      final v = SwageValidator.compose([
        SwageValidator.required(),
        SwageValidator.minLength(8),
      ]);
      expect(v.validate(''), isNotNull);   // required fires first
      expect(v.validate('short'), isNotNull); // minLength fires
      expect(v.validate('longenough'), isNull);
    });
  });

  group('SwageFormController', () {
    late SwageFormSchema schema;
    late SwageFormController controller;

    setUp(() {
      schema = SwageFormSchema(
        id: 'test_form',
        fields: [
          SwageFormField.email(key: 'email', label: 'Email'),
          SwageFormField.password(
            key: 'password',
            label: 'Password',
            validators: [SwageValidator.minLength(8)],
          ),
        ],
        onSubmit: (values) async => null, // always succeeds
      );
      controller = SwageFormController(schema: schema);
    });

    tearDown(() => controller.dispose());

    test('initial values are null', () {
      expect(controller.getValue('email'), isNull);
      expect(controller.getValue('password'), isNull);
    });

    test('setValue updates value', () {
      controller.setValue('email', 'test@example.com');
      expect(controller.getValue('email'), 'test@example.com');
    });

    test('touchField triggers validation', () {
      controller.setValue('email', 'not-valid');
      controller.touchField('email');
      expect(controller.getError('email'), isNotNull);
    });

    test('isValid false when errors present', () {
      controller.setValue('email', 'bad');
      controller.touchField('email');
      expect(controller.isValid, false);
    });

    test('submit returns false when invalid', () async {
      controller.setValue('email', 'notvalid');
      final result = await controller.submit();
      expect(result, false);
    });

    test('submit returns true when valid', () async {
      controller.setValue('email', 'good@example.com');
      controller.setValue('password', 'validpassword');
      final result = await controller.submit();
      expect(result, true);
      expect(controller.isSuccess, true);
    });

    test('reset clears all state', () async {
      controller.setValue('email', 'test@example.com');
      await controller.submit();
      controller.reset();
      expect(controller.getValue('email'), isNull);
      expect(controller.status, SwageFormStatus.idle);
    });

    test('submit error propagates from onSubmit', () async {
      final errorSchema = SwageFormSchema(
        id: 'error_form',
        fields: [SwageFormField.email(key: 'email', label: 'Email')],
        onSubmit: (_) async => 'Server rejected the request',
      );
      final ctrl = SwageFormController(schema: errorSchema);
      ctrl.setValue('email', 'good@example.com');
      final result = await ctrl.submit();
      expect(result, false);
      expect(ctrl.submitError, 'Server rejected the request');
      expect(ctrl.status, SwageFormStatus.error);
      ctrl.dispose();
    });
  });

  group('SwageFormSchema — multi-step', () {
    late SwageFormSchema schema;

    setUp(() {
      schema = SwageFormSchema(
        id: 'multi_step',
        fields: [
          SwageFormField.text(key: 'name', label: 'Name', isRequired: true,
              validators: [SwageValidator.required()]),
          SwageFormField.email(key: 'email', label: 'Email'),
          SwageFormField.password(key: 'password', label: 'Password',
              validators: [SwageValidator.minLength(8)]),
        ],
        steps: const [
          SwageFormStep(title: 'Personal', fieldKeys: ['name', 'email']),
          SwageFormStep(title: 'Security', fieldKeys: ['password']),
        ],
        onSubmit: (_) async => null,
      );
    });

    test('fieldsForStep returns correct fields', () {
      expect(schema.fieldsForStep(0).map((f) => f.key), ['name', 'email']);
      expect(schema.fieldsForStep(1).map((f) => f.key), ['password']);
    });

    test('nextStep advances only when step is valid', () {
      final ctrl = SwageFormController(schema: schema);
      // Step 0 invalid (name empty)
      expect(ctrl.nextStep(), false);
      // Fill required fields
      ctrl.setValue('name', 'Khemmanat');
      ctrl.setValue('email', 'k@example.com');
      expect(ctrl.nextStep(), true);
      expect(ctrl.currentStep, 1);
      ctrl.dispose();
    });

    test('previousStep goes back', () {
      final ctrl = SwageFormController(schema: schema);
      ctrl.setValue('name', 'Khemmanat');
      ctrl.setValue('email', 'k@example.com');
      ctrl.nextStep();
      ctrl.previousStep();
      expect(ctrl.currentStep, 0);
      ctrl.dispose();
    });
  });
}
