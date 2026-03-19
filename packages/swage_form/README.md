# swage_form

Declarative form DSL for the [Swage](https://github.com/khemmanat/swage) Flutter meta-framework. Define fields, validators, and multi-step flows in pure Dart — zero boilerplate.

## Features

- **`SwageFormSchema`** — define your entire form in one place
- **`SwageFormField`** — typed fields: text, email, password, phone, select, checkbox
- **`SwageValidator`** — composable rules: required, email, minLength, pattern, matches, range
- **`SwageFormController`** — manages values, errors, touched state, and submission
- **`SwageFormBuilder`** — renders schema-driven fields as Flutter widgets automatically
- Multi-step form support with per-step validation
- Async validators (e.g. check email uniqueness via API)
- Conditional field visibility via `visibleWhen`

## Installation

```yaml
dependencies:
  swage_core: ^0.1.0
  swage_form: ^0.1.0
```

## Usage

### Define a schema

```dart
final loginSchema = SwageFormSchema(
  id: 'login',
  fields: [
    SwageFormField.email(
      key: 'email',
      label: 'Email address',
    ),
    SwageFormField.password(
      key: 'password',
      label: 'Password',
      validators: [SwageValidator.minLength(8)],
    ),
  ],
  onSubmit: (values) async {
    final result = await authRepo.login(
      email: values['email'] as String,
      password: values['password'] as String,
    );
    return result.isFailure ? result.errorOrNull?.message : null;
  },
);
```

### Use with SwageFormBuilder

```dart
final controller = SwageFormController(schema: loginSchema);

SwageFormBuilder(
  controller: controller,
  builder: (context, fields, submit) => Column(
    children: [
      ...fields,                          // auto-rendered inputs
      if (controller.submitError != null)
        Text(controller.submitError!, style: TextStyle(color: Colors.red)),
      ElevatedButton(
        onPressed: controller.isSubmitting ? null : submit,
        child: Text(controller.isSubmitting ? 'Signing in...' : 'Sign in'),
      ),
    ],
  ),
)
```

### Multi-step forms

```dart
final registerSchema = SwageFormSchema(
  id: 'register',
  fields: [
    SwageFormField.text(key: 'name', label: 'Full name',
        validators: [SwageValidator.required()]),
    SwageFormField.email(key: 'email', label: 'Email'),
    SwageFormField.password(key: 'password', label: 'Password',
        validators: [SwageValidator.minLength(8)]),
    SwageFormField.text(
      key: 'confirm',
      label: 'Confirm password',
      validators: [
        SwageValidator.matches(() => controller.getValue('password') as String? ?? ''),
      ],
    ),
  ],
  steps: const [
    SwageFormStep(title: 'About you', fieldKeys: ['name', 'email']),
    SwageFormStep(title: 'Security',  fieldKeys: ['password', 'confirm']),
  ],
  onSubmit: (values) async => authRepo.register(values),
);

// Navigation
controller.nextStep();     // validates current step first
controller.previousStep();
```

### Integrate with Riverpod

```dart
final formProvider = ChangeNotifierProvider.autoDispose(
  (ref) => SwageFormController(schema: loginSchema),
);

class LoginScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(formProvider);
    return SwageFormBuilder(controller: controller, builder: ...);
  }
}
```

## License

BSD-3-Clause — see [LICENSE](LICENSE)
