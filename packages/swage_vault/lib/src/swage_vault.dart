import 'package:swage_core/swage_core.dart';
import 'swage_vault_config.dart';

/// The unified storage interface for Swage applications.
///
/// Routes reads and writes to the correct backend (prefs, secure, hive)
/// based on the [SwageVaultConfig] for each key, with optional TTL caching.
///
/// ```dart
/// // Register at startup
/// await SwageVault.init(SwageVaultConfig.defaults());
/// SwageDI.registerSingleton<SwageVault>(SwageVault.instance);
///
/// // Use anywhere
/// final vault = SwageDI.get<SwageVault>();
///
/// await vault.write('user_id', '123');
/// final id = await vault.read<String>('user_id');
///
/// await vault.writeSecure('access_token', token);
/// final token = await vault.readSecure('access_token');
///
/// await vault.writeWithTTL('cached_prices', prices, ttl: Duration(minutes: 5));
/// final prices = await vault.read<List>('cached_prices'); // null after 5min
/// ```
class SwageVault {
  SwageVault._(this._config, this._adapters);

  final SwageVaultConfig _config;
  final Map<SwageStorageBackend, SwageStorageAdapter> _adapters;
  final _log = SwageLogger('SwageVault');

  SwageVaultConfig get config => _config;

  static SwageVault? _instance;
  static SwageVault get instance {
    assert(_instance != null, 'Call SwageVault.init() before accessing instance');
    return _instance!;
  }

  /// Initialize vault with the given config. Call once at app startup.
  static Future<void> init(SwageVaultConfig config) async {
    final adapters = <SwageStorageBackend, SwageStorageAdapter>{};
    for (final entry in config.adapterFactories.entries) {
      final adapter = entry.value();
      await adapter.init();
      adapters[entry.key] = adapter;
    }
    _instance = SwageVault._(config, adapters);
  }

  SwageStorageAdapter _adapterFor(SwageStorageBackend backend) {
    final adapter = _adapters[backend];
    assert(adapter != null, 'No adapter registered for $backend');
    return adapter!;
  }

  // ── Standard storage (SharedPreferences) ────────────────────────────────

  Future<SwageResult<void>> write(String key, Object? value) async {
    try {
      await _adapterFor(SwageStorageBackend.prefs).write(key, value);
      _log.debug('Wrote key', {'key': key, 'backend': 'prefs'});
      return const SwageSuccess(null);
    } catch (e) {
      return SwageFailure(SwageStorageError(message: 'Write failed: $e', cause: e));
    }
  }

  Future<T?> read<T>(String key) async {
    try {
      // Check TTL wrapper first
      final raw = await _adapterFor(SwageStorageBackend.prefs).read(key);
      if (raw is Map && raw.containsKey('__swage_ttl__')) {
        final expiry = DateTime.tryParse(raw['__swage_ttl__'] as String);
        if (expiry != null && DateTime.now().isAfter(expiry)) {
          await delete(key);
          _log.debug('TTL expired for key', {'key': key});
          return null;
        }
        return raw['value'] as T?;
      }
      return raw as T?;
    } catch (e) {
      _log.warning('Read failed', {'key': key, 'error': e.toString()});
      return null;
    }
  }

  /// Write with a TTL — value returns null after [ttl] duration.
  Future<SwageResult<void>> writeWithTTL(
    String key,
    Object? value, {
    required Duration ttl,
  }) {
    final expiry = DateTime.now().add(ttl).toIso8601String();
    return write(key, {'value': value, '__swage_ttl__': expiry});
  }

  Future<SwageResult<void>> delete(String key) async {
    try {
      await _adapterFor(SwageStorageBackend.prefs).delete(key);
      return const SwageSuccess(null);
    } catch (e) {
      return SwageFailure(SwageStorageError(message: 'Delete failed: $e', cause: e));
    }
  }

  // ── Secure storage ───────────────────────────────────────────────────────

  Future<SwageResult<void>> writeSecure(String key, String value) async {
    try {
      await _adapterFor(SwageStorageBackend.secure).write(key, value);
      _log.debug('Wrote secure key', {'key': key});
      return const SwageSuccess(null);
    } catch (e) {
      return SwageFailure(
          SwageStorageError(message: 'Secure write failed: $e', cause: e));
    }
  }

  Future<String?> readSecure(String key) async {
    try {
      return await _adapterFor(SwageStorageBackend.secure).read(key) as String?;
    } catch (e) {
      _log.warning('Secure read failed', {'key': key, 'error': e.toString()});
      return null;
    }
  }

  Future<SwageResult<void>> deleteSecure(String key) async {
    try {
      await _adapterFor(SwageStorageBackend.secure).delete(key);
      return const SwageSuccess(null);
    } catch (e) {
      return SwageFailure(
          SwageStorageError(message: 'Secure delete failed: $e', cause: e));
    }
  }

  /// Clear all non-secure storage.
  Future<void> clearAll() async {
    await _adapterFor(SwageStorageBackend.prefs).clear();
    _log.info('Vault cleared');
  }

  /// Clear all secure storage.
  Future<void> clearAllSecure() async {
    await _adapterFor(SwageStorageBackend.secure).clear();
    _log.info('Secure vault cleared');
  }
}

// ── Adapter interface ────────────────────────────────────────────────────────

enum SwageStorageBackend { prefs, secure, hive }

abstract class SwageStorageAdapter {
  Future<void> init();
  Future<void> write(String key, Object? value);
  Future<Object?> read(String key);
  Future<void> delete(String key);
  Future<void> clear();
}
