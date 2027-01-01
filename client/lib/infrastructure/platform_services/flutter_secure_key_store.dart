import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sptm_client/infrastructure/platform_services/secure_key_store.dart';

/// [SecureKeyStore] backed by Keychain, Android Keystore, Windows or libsecret.
class FlutterSecureKeyStore implements SecureKeyStore {
  const FlutterSecureKeyStore([this._storage = _defaultStorage]);

  // The data protection keychain silently drops writes on macOS unless the app
  // has the Keychain Sharing entitlement, which SPTM does not need.
  static const _defaultStorage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  final FlutterSecureStorage _storage;

  @override
  Future<void> put(String key, String secret) =>
      _storage.write(key: key, value: secret);

  @override
  Future<String?> get(String key) => _storage.read(key: key);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
