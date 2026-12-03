import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/portfolio_summary.dart';
import '../repositories/portfolio_repository.dart';

/// HOM-02/03/07: totals, performance series and asset allocation.
class GetPortfolioSummary
    implements UseCase<Fetched<PortfolioSummary>, NoParams> {
  const GetPortfolioSummary(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Fetched<PortfolioSummary>> call(NoParams params) =>
      _repository.fetchSummary();
}
