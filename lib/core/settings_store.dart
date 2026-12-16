import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small key-value store for settings that survive a restart.
abstract interface class SettingsStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

/// Uses secure storage because the identity flow needs that package anyway,
/// which saves adding a second one just for settings.
class SecureSettingsStore implements SettingsStore {
  const SecureSettingsStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

class MemorySettingsStore implements SettingsStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}
