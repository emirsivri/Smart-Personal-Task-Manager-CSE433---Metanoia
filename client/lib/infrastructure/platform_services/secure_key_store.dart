/// Stores small secrets in the operating system's protected storage.
abstract interface class SecureKeyStore {
  Future<void> put(String key, String secret);

  /// Returns the secret stored under [key], or null when there is none.
  Future<String?> get(String key);

  Future<void> delete(String key);
}
