import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../../logging/app_logger.dart';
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
    try {
      return EncryptedHiveCacheStore._(await _openBox(key));
    } on HiveError {
      // The box no longer matches the key (the keystore was reset, e.g. after
      // a backup restore) or the file is damaged. It is only a cache of API
      // responses, so start an empty one rather than failing at launch.
      AppLogger.warn('Offline cache unreadable; starting a new one');
      await Hive.deleteBoxFromDisk(boxName);
      return EncryptedHiveCacheStore._(await _openBox(key));
    }
  }

  /// Deletes the box and its key, so the next [open] starts from scratch.
  /// Used at startup when [open] failed outright (e.g. the keystore threw).
  static Future<void> reset(SecureStore secureStore) async {
    await Hive.deleteBoxFromDisk(boxName);
    await secureStore.delete(SecureKeys.cacheEncryptionKey);
  }

  static Future<Box<String>> _openBox(List<int> key) =>
      Hive.openBox<String>(boxName, encryptionCipher: HiveAesCipher(key));

  /// AES-256 needs exactly 32 key bytes.
  static const _keyLength = 32;

  static Future<List<int>> _encryptionKey(SecureStore store) async {
    final existing = _decodeKey(
      await store.read(SecureKeys.cacheEncryptionKey),
    );
    if (existing != null) return existing;
    // No key, or an unusable one: a new key makes any old box unreadable,
    // and [open] then replaces it.
    final key = Hive.generateSecureKey();
    await store.write(SecureKeys.cacheEncryptionKey, base64Url.encode(key));
    return key;
  }

  static List<int>? _decodeKey(String? stored) {
    if (stored == null) return null;
    try {
      final key = base64Url.decode(stored);
      return key.length == _keyLength ? key : null;
    } on FormatException {
      return null;
    }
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
    jsonEncode({'savedAt': DateTime.now().toIso8601String(), 'data': json}),
  );

  @override
  Future<void> clear() async {
    await _box.clear();
  }
}

/// In-memory implementation: used by tests, and at startup as a fallback when
/// the encrypted store cannot be opened (nothing then touches the disk).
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
