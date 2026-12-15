import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supernova_core/supernova_core.dart';

/// Secrets in the operating system's keychain (#51): Keychain on macOS and
/// iPad, Credential Manager on Windows, Keystore on Android, libsecret on
/// Linux. Keys are prefixed with the app ID.
class KeychainSecretStore implements SecretStore {
  KeychainSecretStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _prefix = 'com.thedino.supernova.';

  @override
  Future<String?> read(String key) => _storage.read(key: '$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: '$_prefix$key', value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: '$_prefix$key');
}
