import 'dart:io';

import 'package:flutter_riverpod/misc.dart';
import 'package:orbit_investor/app/app_interceptors.dart';
import 'package:orbit_investor/app/dev/dev_settings_sheet.dart';
import 'package:orbit_investor/core/data/network/mock/mock_backend.dart';
import 'package:orbit_investor/core/data/network/mock/mock_server_config.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/data/storage/secure_store.dart';
import 'package:orbit_investor/core/presentation/dev/dev_tools.dart';
import 'package:orbit_investor/core/providers.dart';
import 'package:orbit_investor/features/auth/domain/entities/session.dart';
import 'package:orbit_investor/features/auth/presentation/providers/session_controller.dart';

/// Mock-server config used by tests (short latency, no failures by default).
class TestServerConfig extends MockServerConfigNotifier {
  TestServerConfig([this.initial = const MockServerConfig(latency: Duration(milliseconds: 300))]);
  final MockServerConfig initial;

  @override
  MockServerConfig build() => initial;
}

/// Overrides that run the real app stack (Dio, interceptors, mock backend,
/// repositories) against in-memory storage. Assets are read synchronously so
/// they work inside `testWidgets`' fake-async zone.
List<Override> testOverrides({
  InMemorySecureStore? secureStore,
  InMemoryCacheStore? cache,
  Session? initialSession,
  MockServerConfig? serverConfig,
  bool online = true,
}) =>
    [
      secureStoreProvider.overrideWithValue(secureStore ?? InMemorySecureStore()),
      cacheStoreProvider.overrideWithValue(cache ?? InMemoryCacheStore()),
      isOnlineProvider.overrideWithValue(() async => online),
      mockBackendProvider.overrideWithValue(
        MockBackend(
          loadAsset: (file) async => File('assets/mock/$file').readAsStringSync(),
        ),
      ),
      mockServerConfigProvider.overrideWith(
        () => serverConfig == null ? TestServerConfig() : TestServerConfig(serverConfig),
      ),
      initialSessionProvider.overrideWithValue(initialSession),
      appInterceptorsOverride,
      devToolsLauncherProvider.overrideWithValue(showDevSettings),
    ];

Session demoSession({Duration validFor = const Duration(minutes: 30)}) => Session(
      token: MockBackend.issueToken('INV100245', DateTime.now().add(validFor)),
      expiresAt: DateTime.now().add(validFor),
      investor: const Investor(investorId: 'INV100245', name: 'Demo Investor'),
    );
