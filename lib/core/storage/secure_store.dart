import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Key-value storage for secrets, backed by the Android Keystore / iOS
/// Keychain via `flutter_secure_storage`.
///
/// Holds the session token and the key that encrypts the offline cache.
/// SharedPreferences is never used for either (brief 4.4).
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

abstract final class SecureKeys {
  static const sessionToken = 'session_token';
  static const sessionExpiry = 'session_expiry';
  static const sessionInvestor = 'session_investor';
  static const cacheEncryptionKey = 'cache_encryption_key';
}

class FlutterSecureStore implements SecureStore {
  FlutterSecureStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// In-memory implementation for tests.
class InMemorySecureStore implements SecureStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}
