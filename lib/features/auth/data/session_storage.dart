import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/json/json_reader.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/providers.dart';
import '../../../core/storage/secure_store.dart';
import '../domain/session.dart';

/// Persists the session in the platform keystore (`flutter_secure_storage`),
/// never in SharedPreferences (brief 4.4). The password is never stored.
class SessionStorage {
  SessionStorage(this._store);

  final SecureStore _store;

  Future<void> save(Session session) async {
    await _store.write(SecureKeys.sessionToken, session.token);
    await _store.write(
      SecureKeys.sessionExpiry,
      session.expiresAt.toUtc().toIso8601String(),
    );
    await _store.write(
      SecureKeys.sessionInvestor,
      jsonEncode(session.investor.toJson()),
    );
  }

  /// The saved session, or null if there is none or it is unreadable.
  Future<Session?> read() async {
    try {
      final token = await _store.read(SecureKeys.sessionToken);
      final expiry = await _store.read(SecureKeys.sessionExpiry);
      final investor = await _store.read(SecureKeys.sessionInvestor);
      if (token == null || expiry == null || investor == null) return null;
      return Session(
        token: token,
        expiresAt: DateTime.parse(expiry),
        investor: Investor.fromJson(asJsonObject(jsonDecode(investor))),
      );
    } on Object catch (e) {
      // Unreadable (damaged entry, keystore error): start signed out. The
      // clean-up is best-effort - if the keystore itself is failing, startup
      // must still go on.
      AppLogger.warn('Saved session unreadable: ${e.runtimeType}');
      try {
        await clear();
      } on Object catch (e) {
        AppLogger.warn('Could not clear the saved session: ${e.runtimeType}');
      }
      return null;
    }
  }

  Future<void> clear() async {
    await _store.delete(SecureKeys.sessionToken);
    await _store.delete(SecureKeys.sessionExpiry);
    await _store.delete(SecureKeys.sessionInvestor);
  }
}

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(ref.watch(secureStoreProvider)),
);
