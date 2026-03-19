import 'swage_vault.dart';

/// Configuration for [SwageVault] — specify which backends to activate.
class SwageVaultConfig {
  const SwageVaultConfig({required this.adapterFactories});

  final Map<SwageStorageBackend, SwageStorageAdapter Function()> adapterFactories;

  /// Default config: prefs + secure storage enabled.
  factory SwageVaultConfig.defaults() => SwageVaultConfig(
        adapterFactories: {
          SwageStorageBackend.prefs: () => SwagePrefsAdapter(),
          SwageStorageBackend.secure: () => SwageSecureAdapter(),
        },
      );

  /// Full config: prefs + secure + Hive enabled.
  factory SwageVaultConfig.full({String? hiveBoxName}) => SwageVaultConfig(
        adapterFactories: {
          SwageStorageBackend.prefs: () => SwagePrefsAdapter(),
          SwageStorageBackend.secure: () => SwageSecureAdapter(),
          SwageStorageBackend.hive: () => SwageHiveAdapter(hiveBoxName ?? 'swage'),
        },
      );
}

// Adapter stubs — real implementations in separate files
class SwagePrefsAdapter extends SwageStorageAdapter {
  @override Future<void> init() async {}
  @override Future<void> write(String key, Object? value) async {}
  @override Future<Object?> read(String key) async => null;
  @override Future<void> delete(String key) async {}
  @override Future<void> clear() async {}
}

class SwageSecureAdapter extends SwageStorageAdapter {
  @override Future<void> init() async {}
  @override Future<void> write(String key, Object? value) async {}
  @override Future<Object?> read(String key) async => null;
  @override Future<void> delete(String key) async {}
  @override Future<void> clear() async {}
}

class SwageHiveAdapter extends SwageStorageAdapter {
  SwageHiveAdapter(this.boxName);
  final String boxName;
  @override Future<void> init() async {}
  @override Future<void> write(String key, Object? value) async {}
  @override Future<Object?> read(String key) async => null;
  @override Future<void> delete(String key) async {}
  @override Future<void> clear() async {}
}
