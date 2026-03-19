import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swage_core/swage_core.dart';
import 'package:swage_network/swage_network.dart';
import 'package:swage_form/swage_form.dart';
import 'package:swage_vault/swage_vault.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final authFormProvider = ChangeNotifierProvider.autoDispose((ref) {
  return SwageFormController(schema: _buildLoginSchema(ref));
});

SwageFormSchema _buildLoginSchema(Ref ref) {
  return SwageFormSchema(
    id: 'login',
    fields: [
      SwageFormField.email(
        key: 'email',
        label: 'Email address',
        hint: 'you@example.com',
      ),
      SwageFormField.password(
        key: 'password',
        label: 'Password',
        validators: [SwageValidator.minLength(6)],
      ),
    ],
    onSubmit: (values) async {
      // swage_network: typed request, result-based error handling
      final client = SwageDI.get<SwageClient>();
      final result = await client.get<Map<String, dynamic>>(
        '/users/1', // jsonplaceholder demo endpoint
        fromJson: (data) => data as Map<String, dynamic>,
      );

      return result.when(
        success: (user) async {
          // swage_vault: persist auth state securely
          final vault = SwageDI.get<SwageVault>();
          await vault.writeSecure('access_token', 'demo_token_${user['id']}');
          await vault.writeWithTTL(
            'current_user',
            user,
            ttl: const Duration(hours: 1),
          );
          return null; // null = success
        },
        failure: (error) => error.message,
      );
    },
  );
}

// ── Screen ───────────────────────────────────────────────────────────────────

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(authFormProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SwageBadge(),
                  const SizedBox(height: 32),
                  Text(
                    'Sign in',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Built with swage_form + swage_network + swage_vault',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                  const SizedBox(height: 32),

                  // swage_form: SwageFormBuilder renders fields from schema
                  SwageFormBuilder(
                    controller: controller,
                    builder: (context, fields, submit) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...fields,
                        const SizedBox(height: 8),

                        // Submit error from server
                        if (controller.submitError != null)
                          _ErrorBanner(message: controller.submitError!),

                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: controller.isSubmitting ? null : submit,
                          child: controller.isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Sign in'),
                        ),
                      ],
                    ),
                  ),

                  // Success state
                  if (controller.isSuccess) ...[
                    const SizedBox(height: 24),
                    _SuccessCard(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SwageBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.local_fire_department_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'swage',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 18),
            const SizedBox(width: 8),
            Text('Signed in successfully',
                style: TextStyle(
                    color: Colors.green.shade800, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 8),
          Text(
            'Token saved to SwageVault secure storage.\nUser data cached with 1hr TTL.',
            style: TextStyle(color: Colors.green.shade700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
