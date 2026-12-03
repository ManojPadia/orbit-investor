import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';
import 'package:orbit_investor/features/auth/data/datasources/session_local_data_source.dart';
import 'package:orbit_investor/features/auth/data/models/session_model.dart';

import '../../../helpers/test_overrides.dart';

void main() {
  late InMemorySecureStore secure;
  late SecureSessionLocalDataSource storage;

  setUp(() {
    secure = InMemorySecureStore();
    storage = SecureSessionLocalDataSource(secure);
  });

  test('round-trips the session through the keystore', () async {
    final session = demoSession();
    await storage.save(SessionModel.fromEntity(session));

    final restored = await storage.read();
    expect(restored?.token, session.token);
    expect(restored?.expiresAt.toUtc(), session.expiresAt.toUtc());
    expect(restored?.investor.investorId, 'INV100245');
    expect(restored?.investor.name, 'Demo Investor');
  });

  test(
    'stores only the token, expiry and investor - never a password',
    () async {
      await storage.save(SessionModel.fromEntity(demoSession()));
      expect(secure.values.keys, {
        SecureKeys.sessionToken,
        SecureKeys.sessionExpiry,
        SecureKeys.sessionInvestor,
      });
    },
  );

  test('nothing saved → null', () async {
    expect(await storage.read(), isNull);
  });

  test('a partial session → null', () async {
    await storage.save(SessionModel.fromEntity(demoSession()));
    await secure.delete(SecureKeys.sessionExpiry);
    expect(await storage.read(), isNull);
  });

  for (final (field, value) in [
    (SecureKeys.sessionExpiry, 'not a date'),
    (SecureKeys.sessionInvestor, '{broken json'),
    (SecureKeys.sessionInvestor, '[1, 2]'),
  ]) {
    test('an unreadable $field → null, and everything is wiped', () async {
      await storage.save(SessionModel.fromEntity(demoSession()));
      secure.values[field] = value;

      expect(await storage.read(), isNull);
      expect(secure.values, isEmpty);
    });
  }

  test('clear removes every session key', () async {
    await storage.save(SessionModel.fromEntity(demoSession()));
    await storage.clear();
    expect(secure.values, isEmpty);
    expect(await storage.read(), isNull);
  });

  test('SessionModel survives the JSON it is restored from', () {
    final s = demoSession();
    expect(
      SessionModel.fromJson({
        'token': s.token,
        'expiresAt': s.expiresAt.toIso8601String(),
        'investor': {'investorId': 'INV1', 'name': 'A'},
      }).investor.investorId,
      'INV1',
    );
  });

  test('a failing keystore reads as signed out instead of throwing', () async {
    final broken = SecureSessionLocalDataSource(_ThrowingSecureStore());
    expect(await broken.read(), isNull);
  });
}

/// A keystore whose every call fails, like a damaged Android Keystore.
class _ThrowingSecureStore implements SecureStore {
  @override
  Future<String?> read(String key) => throw StateError('keystore');
  @override
  Future<void> write(String key, String value) => throw StateError('keystore');
  @override
  Future<void> delete(String key) => throw StateError('keystore');
  @override
  Future<void> deleteAll() => throw StateError('keystore');
}
