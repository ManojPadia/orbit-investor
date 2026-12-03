import '../../../../core/data/storage/cache_store.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/session_repository.dart';
import '../datasources/session_local_data_source.dart';
import '../models/session_model.dart';

/// The session lives in the keystore; the financial data it was allowed to
/// see lives in the encrypted offline cache. Both start and end together.
class SessionRepositoryImpl implements SessionRepository {
  const SessionRepositoryImpl(this._local, this._cache);

  final SessionLocalDataSource _local;
  final CacheStore _cache;

  @override
  Future<void> start(Session session) async {
    await _cache.clear();
    await _local.save(SessionModel.fromEntity(session));
  }

  @override
  Future<Session?> restore() async => (await _local.read())?.toEntity();

  @override
  Future<void> end() async {
    await _local.clear();
    await _cache.clear();
  }
}
