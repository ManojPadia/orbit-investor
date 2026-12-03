import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'constants/app_constants.dart';
import 'data/network/api_client.dart';
import 'data/network/api_endpoints.dart';
import 'data/network/mock/mock_api_interceptor.dart';
import 'data/network/mock/mock_backend.dart';
import 'data/network/mock/mock_server_config.dart';
import 'data/storage/cache_store.dart';
import 'data/storage/secure_store.dart';

/// App-wide infrastructure providers. Features depend on these, never on
/// concrete classes, so tests can override any of them.

/// The current time. A provider so date rules (e.g. "SIP due soon") are
/// testable with a fixed clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Copies text to the system clipboard. A provider so widget tests can
/// observe it without a platform channel.
final copyToClipboardProvider = Provider<Future<void> Function(String text)>(
  (ref) => (text) => Clipboard.setData(ClipboardData(text: text)),
);

/// Opens the platform share sheet with [text].
final shareTextProvider = Provider<Future<void> Function(String text)>(
  (ref) => (text) => SharePlus.instance.share(ShareParams(text: text)),
);

final secureStoreProvider = Provider<SecureStore>((ref) => FlutterSecureStore());

/// Opened asynchronously in `main()` and injected with `overrideWithValue`.
final cacheStoreProvider = Provider<CacheStore>(
  (ref) => throw UnimplementedError('cacheStoreProvider must be overridden'),
);

/// Whether the device currently has a network connection.
final isOnlineProvider = Provider<Future<bool> Function()>((ref) {
  final connectivity = Connectivity();
  return () async {
    final results = await connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  };
});

/// Runtime behaviour of the mock server (latency, simulated failures).
class MockServerConfigNotifier extends Notifier<MockServerConfig> {
  @override
  MockServerConfig build() => const MockServerConfig();

  void update(MockServerConfig config) => state = config;
}

final mockServerConfigProvider =
    NotifierProvider<MockServerConfigNotifier, MockServerConfig>(
  MockServerConfigNotifier.new,
);

final mockBackendProvider = Provider<MockBackend>(
  (ref) => MockBackend(
    loadAsset: (file) => rootBundle.loadString('assets/mock/$file'),
  ),
);

/// Interceptors added by features (e.g. auth) before the mock server.
final extraInterceptorsProvider = Provider<List<Interceptor>>((ref) => const []);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      sendTimeout: AppConstants.sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  // Order matters: feature interceptors (auth header) run first, the mock
  // server last - exactly where a real network call would happen.
  dio.interceptors
    ..addAll(ref.watch(extraInterceptorsProvider))
    ..add(
      MockApiInterceptor(
        backend: ref.watch(mockBackendProvider),
        config: () => ref.read(mockServerConfigProvider),
        isOnline: ref.watch(isOnlineProvider),
      ),
    );
  // Deliberately no LogInterceptor: request/response bodies contain
  // credentials and financial data (brief 4.4).
  ref.onDispose(dio.close);
  return dio;
});

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);
