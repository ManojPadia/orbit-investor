import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/json_reader.dart';
import '../../../../core/data/network/cached_fetch.dart';
import '../../../../core/data/storage/cache_store.dart';
import '../../../../core/domain/fetched.dart';
import '../../domain/entities/sip.dart';
import '../../domain/repositories/sip_repository.dart';
import '../datasources/sip_remote_data_source.dart';
import '../models/sip_model.dart';

/// Network-first: the remote data source, with the encrypted [CacheStore] as
/// the local fallback.
class SipRepositoryImpl implements SipRepository {
  const SipRepositoryImpl(this._remote, this._cache);

  final SipRemoteDataSource _remote;
  final CacheStore _cache;

  @override
  Future<Fetched<ActiveSips>> fetchActiveSips() => networkFirst(
        cache: _cache,
        cacheKey: CacheKeys.activeSips,
        fetchRaw: _remote.fetchActiveSips,
        parse: (json) => ActiveSipsModel.fromJson(asJsonObject(json)).toEntity(),
      );
}
