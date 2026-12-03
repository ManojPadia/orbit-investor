import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/providers.dart';
import 'core/storage/install_marker.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/application/session_controller.dart';
import 'features/auth/data/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();

  // Portrait only (brief COM-05).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // No step below can throw: a failure before runApp is a blank screen.
  await initLocalStorage();
  final secureStore = FlutterSecureStore();
  await wipeSecretsOnFreshInstall(secureStore, HiveInstallMarker());

  // Encrypted offline cache; its AES key lives in the platform keystore.
  final cache = await openCacheSafely(secureStore);

  // Restore a previous session (token + expiry) from the keystore.
  final session = await SessionStorage(secureStore).read();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically by default. The
      // brief wants failures surfaced with an explicit Retry button instead.
      retry: (retryCount, error) => null,
      overrides: [
        secureStoreProvider.overrideWithValue(secureStore),
        cacheStoreProvider.overrideWithValue(cache),
        initialSessionProvider.overrideWithValue(session),
        appInterceptorsOverride,
      ],
      child: const OrbitApp(),
    ),
  );
}
