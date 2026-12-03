import '../../../../core/domain/usecase.dart';
import '../entities/session.dart';
import '../repositories/session_repository.dart';

/// The session saved by a previous run, or null. Expiry is checked by the
/// caller against its clock.
class RestoreSession implements UseCase<Session?, NoParams> {
  const RestoreSession(this._repository);

  final SessionRepository _repository;

  @override
  Future<Session?> call(NoParams params) => _repository.restore();
}
