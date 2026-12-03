import '../../../../core/domain/usecase.dart';
import '../repositories/session_repository.dart';

/// Logout or expiry: forget the token and wipe the offline cache (brief 4.4).
class EndSession implements UseCase<void, NoParams> {
  const EndSession(this._repository);

  final SessionRepository _repository;

  @override
  Future<void> call(NoParams params) => _repository.end();
}
