import 'dart:convert';

import 'package:hive_ce/hive.dart';

import 'secure_store.dart';

/// A cached API response and when it was saved.
class CachedJson {
  const CachedJson(this.data, this.savedAt);
  final Object? data;
  final DateTime savedAt;
}

/// Offline cache of API responses (portfolio, holdings, transactions...).
///
/// Financial data is sensitive, so the production implementation encrypts
/// everything at rest (brief 4.4).
abstract interface class CacheStore {
  Future<CachedJson?> read(String key);
  Future<void> write(String key, Object? json);

  /// Wipes everything, e.g. on logout.
  Future<void> clear();
}

/// [CacheStore] backed by a Hive box encrypted with AES-256.
///
/// The 256-bit key is generated once with a secure RNG and kept in the
/// platform keystore through [SecureStore]; it never touches plain storage.
/// Responses are stored as JSON strings with their save time, so no Hive type
/// adapters are needed.
class EncryptedHiveCacheStore implements CacheStore {
  EncryptedHiveCacheStore._(this._box);

  static const boxName = 'secure_api_cache';

  final Box<String> _box;

  static Future<EncryptedHiveCacheStore> open(SecureStore secureStore) async {
    final key = await _encryptionKey(secureStore);
    final box = await Hive.openBox<String>(
      boxName,
      encryptionCipher: HiveAesCipher(key),
    );
    return EncryptedHiveCacheStore._(box);
  }

  static Future<List<int>> _encryptionKey(SecureStore store) async {
    final existing = await store.read(SecureKeys.cacheEncryptionKey);
    if (existing != null) return base64Url.decode(existing);
    final key = Hive.generateSecureKey();
    await store.write(SecureKeys.cacheEncryptionKey, base64Url.encode(key));
    return key;
  }

  @override
  Future<CachedJson?> read(String key) async {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final savedAt = DateTime.parse(map['savedAt'] as String);
      return CachedJson(map['data'], savedAt);
    } on Object {
      // A corrupt entry is dropped rather than crashing the app.
      await _box.delete(key);
      return null;
    }
  }

  @override
  Future<void> write(String key, Object? json) => _box.put(
        key,
        jsonEncode({
          'savedAt': DateTime.now().toIso8601String(),
          'data': json,
        }),
      );

  @override
  Future<void> clear() async {
    await _box.clear();
  }
}

/// In-memory implementation for tests.
class InMemoryCacheStore implements CacheStore {
  final Map<String, CachedJson> entries = {};

  @override
  Future<CachedJson?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, Object? json) async =>
      entries[key] = CachedJson(json, DateTime.now());

  @override
  Future<void> clear() async => entries.clear();
}
