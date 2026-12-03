import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';

/// Brief 4.4: financial data is never stored in plain text.
void main() {
  late Directory dir;
  const key = 'portfolio_summary';
  const payload = {
    'investorName': 'Demo Investor',
    'currentValue': 510273.22,
    'folioNumber': '1029384756',
  };

  File boxFile() => File('${dir.path}/${EncryptedHiveCacheStore.boxName}.hive');

  setUp(() {
    dir = Directory.systemTemp.createTempSync('orbit_cache_test');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  test('the file on disk holds no readable financial data', () async {
    final secure = InMemorySecureStore();
    final store = await EncryptedHiveCacheStore.open(secure);
    await store.write(key, payload);
    await Hive.close();

    final onDisk = latin1.decode(boxFile().readAsBytesSync());
    expect(onDisk, isNot(contains('510273.22')));
    expect(onDisk, isNot(contains('Demo Investor')));
    expect(onDisk, isNot(contains('1029384756')));
    expect(onDisk, isNot(contains('currentValue')));
    // The AES key lives in the keystore, not next to the data.
    expect(secure.values[SecureKeys.cacheEncryptionKey], isNotNull);
    expect(
      onDisk,
      isNot(contains(secure.values[SecureKeys.cacheEncryptionKey]!)),
    );
  });

  test('data survives a relaunch with the same keystore key', () async {
    final secure = InMemorySecureStore();
    await (await EncryptedHiveCacheStore.open(secure)).write(key, payload);
    await Hive.close();

    final reopened = await EncryptedHiveCacheStore.open(secure);
    final cached = await reopened.read(key);
    expect(cached?.data, payload);
    expect(cached?.savedAt, isNotNull);
  });

  test(
    'a lost key never exposes the data and never fails the launch',
    () async {
      await (await EncryptedHiveCacheStore.open(InMemorySecureStore()))
          .write(key, payload);
      await Hive.close();

      // A fresh keystore means a new key: the old box cannot be decrypted, so
      // it is replaced by an empty, working one.
      final other = await EncryptedHiveCacheStore.open(InMemorySecureStore());
      expect(await other.read(key), isNull);
      await other.write(key, payload);
      expect((await other.read(key))?.data, payload);
    },
  );

  test('a damaged key in the keystore is replaced, not fatal', () async {
    final secure = InMemorySecureStore();
    await (await EncryptedHiveCacheStore.open(secure)).write(key, payload);
    await Hive.close();

    for (final bad in [
      'not base64!',
      base64Url.encode([1, 2, 3]),
    ]) {
      secure.values[SecureKeys.cacheEncryptionKey] = bad;
      final store = await EncryptedHiveCacheStore.open(secure);
      expect(await store.read(key), isNull, reason: bad);
      expect(secure.values[SecureKeys.cacheEncryptionKey], isNot(bad));
      await Hive.close();
    }
  });

  test('clear wipes every entry', () async {
    final store = await EncryptedHiveCacheStore.open(InMemorySecureStore());
    await store.write(key, payload);
    await store.write('holdings', const <String, Object>{});
    await store.clear();
    expect(await store.read(key), isNull);
    expect(await store.read('holdings'), isNull);
  });
}
