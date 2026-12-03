/// Composition root of the SIPs feature: the only file that knows both the
/// domain contract and its data-layer implementation.
library;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/datasources/sip_remote_data_source.dart';
import 'data/repositories/sip_repository_impl.dart';
import 'domain/repositories/sip_repository.dart';
import 'domain/usecases/get_active_sips.dart';

final sipRepositoryProvider = Provider<SipRepository>(
  (ref) => SipRepositoryImpl(
    SipRemoteDataSourceImpl(ref.watch(apiClientProvider)),
    ref.watch(cacheStoreProvider),
  ),
);

final getActiveSipsProvider = Provider<GetActiveSips>(
  (ref) => GetActiveSips(ref.watch(sipRepositoryProvider)),
);
