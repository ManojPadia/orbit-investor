import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/holding.dart';
import '../repositories/portfolio_repository.dart';

/// POR-01/02: every holding, in API order, with the portfolio totals.
class GetHoldings implements UseCase<Fetched<Holdings>, NoParams> {
  const GetHoldings(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Fetched<Holdings>> call(NoParams params) =>
      _repository.fetchHoldings();
}
