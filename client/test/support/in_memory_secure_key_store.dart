import 'package:sptm_client/infrastructure/platform_services/platform_services.dart';

/// Deterministic [SecureKeyStore] for tests.
class InMemorySecureKeyStore implements SecureKeyStore {
  final Map<String, String> _secrets = {};

  @override
  Future<void> put(String key, String secret) async => _secrets[key] = secret;

  @override
  Future<String?> get(String key) async => _secrets[key];

  @override
  Future<void> delete(String key) async => _secrets.remove(key);
}
