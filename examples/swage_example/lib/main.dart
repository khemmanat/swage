import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swage_core/swage_core.dart';
import 'package:swage_network/swage_network.dart';
import 'package:swage_vault/swage_vault.dart';
import 'features/auth/auth_screen.dart';

/// Swage example app — demonstrates all four packages working together.
///
/// Boot sequence:
///   1. SwageVault.init()  — storage is ready
///   2. SwageDI setup      — register singleton services
///   3. Run app
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Boot vault (SharedPreferences + SecureStorage)
  await SwageVault.init(SwageVaultConfig.defaults());
  final vault = SwageVault.instance;

  // 2. Wire up DI
  SwageDI.registerSingleton<SwageVault>(vault);

  SwageDI.registerSingleton<SwageClient>(
    SwageClient(
      SwageNetworkConfig(
        baseUrl: 'https://jsonplaceholder.typicode.com',
        auth: SwageAuthConfig(
          tokenProvider: () => vault.readSecure('access_token'),
          refreshTokenProvider: () async {
            // In a real app: call your refresh endpoint
            return null;
          },
          onRefreshFailed: () async {
            await vault.deleteSecure('access_token');
            // Navigate to login
          },
        ),
      ),
    ),
  );

  runApp(const ProviderScope(child: SwageExampleApp()));
}

class SwageExampleApp extends StatelessWidget {
  const SwageExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Swage Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF534AB7)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const SwageErrorBoundary(child: AuthScreen()),
      debugShowCheckedModeBanner: false,
    );
  }
}
