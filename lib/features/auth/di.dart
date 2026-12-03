/// Composition root of the auth feature: the only file that knows both the
/// domain contracts and their data-layer implementations. Presentation reads
/// the use-case providers; tests override any provider here.
library;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/session_local_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/session_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/session_repository.dart';
import 'domain/usecases/end_session.dart';
import 'domain/usecases/login.dart';
import 'domain/usecases/restore_session.dart';
import 'domain/usecases/start_session.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    AuthRemoteDataSourceImpl(ref.watch(apiClientProvider)),
  ),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepositoryImpl(
    SecureSessionLocalDataSource(ref.watch(secureStoreProvider)),
    ref.watch(cacheStoreProvider),
  ),
);

final loginProvider = Provider<Login>(
  (ref) => Login(ref.watch(authRepositoryProvider)),
);

final startSessionProvider = Provider<StartSession>(
  (ref) => StartSession(ref.watch(sessionRepositoryProvider)),
);

final endSessionProvider = Provider<EndSession>(
  (ref) => EndSession(ref.watch(sessionRepositoryProvider)),
);

final restoreSessionProvider = Provider<RestoreSession>(
  (ref) => RestoreSession(ref.watch(sessionRepositoryProvider)),
);
