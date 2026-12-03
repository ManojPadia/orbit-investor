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

  /// Removes every secret this app stored (fresh-install clean-up).
  Future<void> deleteAll();
}

abstract final class SecureKeys {
  static const sessionToken = 'session_token';
  static const sessionExpiry = 'session_expiry';
  static const sessionInvestor = 'session_investor';
  static const cacheEncryptionKey = 'cache_encryption_key';
}

class FlutterSecureStore implements SecureStore {
  FlutterSecureStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage(iOptions: _iosOptions);

  /// `_this_device`: secrets never leave this phone through iCloud Keychain
  /// or an encrypted backup restored onto another device. `first_unlock`:
  /// still readable if iOS wakes the app in the background after a reboot.
  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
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

  @override
  Future<void> deleteAll() async => values.clear();
}
