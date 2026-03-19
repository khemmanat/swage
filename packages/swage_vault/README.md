# swage_vault

Unified local storage for the [Swage](https://github.com/khemmanat/swage) Flutter meta-framework. One consistent API over SharedPreferences, FlutterSecureStorage, and Hive — with TTL cache support built in.

## Features

- **`SwageVault`** — single interface for all local storage needs
- **TTL cache** — `writeWithTTL()` automatically expires stale data
- **Secure storage** — `writeSecure / readSecure` backed by Keychain / Keystore
- **Pluggable adapters** — swap backends without changing call sites
- **`SwageVaultConfig`** — configure which backends to activate
- Integrates with `swage_network` — cache API responses with automatic expiry

## Installation

```yaml
dependencies:
  swage_core: ^0.1.0
  swage_vault: ^0.1.0
```

## Usage

### Initialize at app startup

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SwageVault.init(SwageVaultConfig.defaults()); // prefs + secure
  SwageDI.registerSingleton<SwageVault>(SwageVault.instance);

  runApp(MyApp());
}
```

### Basic read/write

```dart
final vault = SwageDI.get<SwageVault>();

// Standard (SharedPreferences)
await vault.write('onboarding_complete', true);
final done = await vault.read<bool>('onboarding_complete');

// Secure (Keychain / Keystore)
await vault.writeSecure('access_token', token);
final token = await vault.readSecure('access_token');

// Delete
await vault.delete('onboarding_complete');
await vault.deleteSecure('access_token');
```

### TTL caching — perfect for API responses

```dart
// Cache for 5 minutes
await vault.writeWithTTL(
  'stock_prices',
  prices,
  ttl: Duration(minutes: 5),
);

// Returns null after TTL expires — automatically cleaned up
final cached = await vault.read<List>('stock_prices');
if (cached == null) {
  // Cache miss — fetch from API
}
```

### Logout flow

```dart
Future<void> logout() async {
  final vault = SwageDI.get<SwageVault>();
  await vault.clearAllSecure(); // wipe tokens
  await vault.clearAll();       // wipe prefs cache
  navigateToLogin();
}
```

### Full config (with Hive)

```dart
await SwageVault.init(SwageVaultConfig.full(hiveBoxName: 'app_cache'));
```

## License

BSD-3-Clause — see [LICENSE](LICENSE)
