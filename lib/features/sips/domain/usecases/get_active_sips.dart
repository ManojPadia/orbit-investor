import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/sip.dart';
import '../repositories/sip_repository.dart';

/// HOM-09: the investor's active SIPs, in API order.
class GetActiveSips implements UseCase<Fetched<ActiveSips>, NoParams> {
  const GetActiveSips(this._repository);

  final SipRepository _repository;

  @override
  Future<Fetched<ActiveSips>> call(NoParams params) =>
      _repository.fetchActiveSips();
}
