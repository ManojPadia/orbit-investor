import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/storage/cache_store.dart';
import 'core/storage/secure_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only (brief COM-05).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Encrypted offline cache; its AES key lives in the platform keystore.
  await Hive.initFlutter();
  final secureStore = FlutterSecureStore();
  final cache = await EncryptedHiveCacheStore.open(secureStore);

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically by default. The
      // brief wants failures surfaced with an explicit Retry button instead.
      retry: (retryCount, error) => null,
      overrides: [
        secureStoreProvider.overrideWithValue(secureStore),
        cacheStoreProvider.overrideWithValue(cache),
      ],
      child: const OrbitApp(),
    ),
  );
}
