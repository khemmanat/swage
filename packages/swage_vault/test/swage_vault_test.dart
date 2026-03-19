import 'package:flutter_test/flutter_test.dart';
import 'package:swage_vault/swage_vault.dart';

/// Minimal in-memory adapter for testing
class _MemoryAdapter extends SwageStorageAdapter {
  final Map<String, Object?> _store = {};

  @override Future<void> init() async {}
  @override Future<void> write(String key, Object? value) async => _store[key] = value;
  @override Future<Object?> read(String key) async => _store[key];
  @override Future<void> delete(String key) async => _store.remove(key);
  @override Future<void> clear() async => _store.clear();
}

Future<SwageVault> _buildTestVault() async {
  final config = SwageVaultConfig(
    adapterFactories: {
      SwageStorageBackend.prefs: () => _MemoryAdapter(),
      SwageStorageBackend.secure: () => _MemoryAdapter(),
    },
  );
  await SwageVault.init(config);
  return SwageVault.instance;
}

void main() {
  group('SwageVault', () {
    late SwageVault vault;

    setUp(() async => vault = await _buildTestVault());

    test('write and read round-trips a value', () async {
      await vault.write('key1', 'hello');
      final result = await vault.read<String>('key1');
      expect(result, 'hello');
    });

    test('read returns null for missing key', () async {
      final result = await vault.read<String>('missing');
      expect(result, isNull);
    });

    test('delete removes a value', () async {
      await vault.write('to_delete', 42);
      await vault.delete('to_delete');
      expect(await vault.read<int>('to_delete'), isNull);
    });

    test('writeWithTTL returns value before expiry', () async {
      await vault.writeWithTTL('ttl_key', 'fresh', ttl: Duration(minutes: 5));
      final result = await vault.read<String>('ttl_key');
      // TTL wraps in a map — value is unwrapped by read()
      expect(result, 'fresh');
    });

    test('write returns SwageSuccess', () async {
      final result = await vault.write('k', 'v');
      expect(result.isSuccess, true);
    });

    test('secure read/write round-trips', () async {
      await vault.writeSecure('token', 'abc123');
      final value = await vault.readSecure('token');
      expect(value, 'abc123');
    });

    test('clearAll empties prefs storage', () async {
      await vault.write('a', 1);
      await vault.write('b', 2);
      await vault.clearAll();
      expect(await vault.read<int>('a'), isNull);
    });
  });
}
