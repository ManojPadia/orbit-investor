import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/app_interceptors.dart';
import 'app/bootstrap.dart';
import 'app/dev/dev_settings_sheet.dart';
import 'core/data/storage/install_marker.dart';
import 'core/data/storage/secure_store.dart';
import 'core/domain/usecase.dart';
import 'core/presentation/dev/dev_tools.dart';
import 'core/providers.dart';
import 'features/auth/di.dart';
import 'features/auth/presentation/providers/session_controller.dart';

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

  final infrastructure = [
    secureStoreProvider.overrideWithValue(secureStore),
    cacheStoreProvider.overrideWithValue(cache),
  ];

  // Restore a previous session (token + expiry) from the keystore, through
  // the same use case and wiring the app uses.
  final startup = ProviderContainer(overrides: infrastructure);
  final session = await startup.read(restoreSessionProvider)(const NoParams());
  startup.dispose();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically by default. The
      // brief wants failures surfaced with an explicit Retry button instead.
      retry: (retryCount, error) => null,
      overrides: [
        ...infrastructure,
        initialSessionProvider.overrideWithValue(session),
        appInterceptorsOverride,
        devToolsLauncherProvider.overrideWithValue(showDevSettings),
      ],
      child: const OrbitApp(),
    ),
  );
}
