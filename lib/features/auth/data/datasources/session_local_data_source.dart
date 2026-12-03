import 'dart:convert';

import '../../../../core/data/json_reader.dart';
import '../../../../core/data/storage/secure_store.dart';
import '../../../../core/logging/app_logger.dart';
import '../models/session_model.dart';

/// Persists the session in the platform keystore (`flutter_secure_storage`),
/// never in SharedPreferences (brief 4.4). The password is never stored.
abstract interface class SessionLocalDataSource {
  Future<void> save(SessionModel session);

  /// The saved session, or null if there is none or it is unreadable.
  Future<SessionModel?> read();

  Future<void> clear();
}

class SecureSessionLocalDataSource implements SessionLocalDataSource {
  const SecureSessionLocalDataSource(this._store);

  final SecureStore _store;

  @override
  Future<void> save(SessionModel session) async {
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

  @override
  Future<SessionModel?> read() async {
    try {
      final token = await _store.read(SecureKeys.sessionToken);
      final expiry = await _store.read(SecureKeys.sessionExpiry);
      final investor = await _store.read(SecureKeys.sessionInvestor);
      if (token == null || expiry == null || investor == null) return null;
      return SessionModel(
        token: token,
        expiresAt: DateTime.parse(expiry),
        investor: InvestorModel.fromJson(asJsonObject(jsonDecode(investor))),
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

  @override
  Future<void> clear() async {
    await _store.delete(SecureKeys.sessionToken);
    await _store.delete(SecureKeys.sessionExpiry);
    await _store.delete(SecureKeys.sessionInvestor);
  }
}
