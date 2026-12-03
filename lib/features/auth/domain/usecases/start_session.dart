import '../../../../core/domain/usecase.dart';
import '../entities/session.dart';
import '../repositories/session_repository.dart';

/// A fresh login always starts from an empty offline cache, so data left
/// from an earlier session can never be shown to this user.
class StartSession implements UseCase<void, Session> {
  const StartSession(this._repository);

  final SessionRepository _repository;

  @override
  Future<void> call(Session session) => _repository.start(session);
}
